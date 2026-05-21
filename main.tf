locals {
  inferred_owner_email  = var.service_account_key_path != null ? try(jsondecode(file(var.service_account_key_path)).credentials.iss, null) : null
  effective_owner_email = coalesce(var.project_owner_email, local.inferred_owner_email)
  effective_project_id  = var.project_id != null ? var.project_id : stackit_resourcemanager_project.project[0].project_id
  effective_bucket_name = var.objectstorage_bucket_name != null ? var.objectstorage_bucket_name : "cmf-static-content-${substr(replace(local.effective_project_id, "-", ""), 0, 12)}"
  static_index_html     = <<-HTML
  <!doctype html>
  <html lang="de">
  <head>
    <meta charset="utf-8">
    <meta name="viewport" content="width=device-width, initial-scale=1">
    <title>STACKIT CMF Static Webserver</title>
  </head>
  <body>
    <main>
      <h1>${var.webserver_message}</h1>
    </main>
  </body>
  </html>
  HTML
  webserver_user_data = <<-CLOUDINIT
  #!/bin/bash
  set -euo pipefail
  mkdir -p /opt/static-site
  cat > /opt/static-site/index.html <<'EOF'
  ${local.static_index_html}
  EOF

  cat > /etc/systemd/system/static-site.service <<'EOF'
  [Unit]
  Description=Static Site HTTP Server
  After=network.target

  [Service]
  Type=simple
  WorkingDirectory=/opt/static-site
  ExecStart=/usr/bin/python3 -m http.server 80 --bind 0.0.0.0
  Restart=always
  RestartSec=2

  [Install]
  WantedBy=multi-user.target
  EOF

  systemctl daemon-reload
  systemctl enable --now static-site.service
  CLOUDINIT

  lb_options = merge(
    {
      private_network_only = false
    },
    var.setup_observability ? {
      observability = {
        logs = {
          credentials_ref = stackit_loadbalancer_observability_credential.lb_observability[0].credentials_ref
          push_url        = stackit_observability_instance.platform[0].logs_push_url
        }
        metrics = {
          credentials_ref = stackit_loadbalancer_observability_credential.lb_observability[0].credentials_ref
          push_url        = stackit_observability_instance.platform[0].metrics_push_url
        }
      }
    } : {}
  )
}

resource "stackit_resourcemanager_project" "project" {
  count = var.setup_project && var.project_id == null && var.parent_container_id != null ? 1 : 0

  parent_container_id = var.parent_container_id
  name                = var.project_name
  owner_email         = local.effective_owner_email
}

resource "stackit_observability_instance" "platform" {
  count      = var.setup_observability ? 1 : 0
  project_id = local.effective_project_id
  name       = var.observability_name
  plan_name  = var.observability_plan_name
}

resource "stackit_observability_credential" "platform" {
  count       = var.setup_observability ? 1 : 0
  project_id  = local.effective_project_id
  instance_id = stackit_observability_instance.platform[0].instance_id
  description = "CMF static webserver LB integration"
}

resource "stackit_loadbalancer_observability_credential" "lb_observability" {
  count        = var.setup_observability ? 1 : 0
  project_id   = local.effective_project_id
  display_name = "cmf-static-lb-observability"
  username     = stackit_observability_credential.platform[0].username
  password     = stackit_observability_credential.platform[0].password
}

resource "stackit_objectstorage_credentials_group" "static" {
  count      = var.setup_workload ? 1 : 0
  project_id = local.effective_project_id
  name       = var.objectstorage_credentials_group_name
}

resource "stackit_objectstorage_bucket" "static" {
  count      = var.setup_workload ? 1 : 0
  depends_on = [stackit_objectstorage_credentials_group.static]

  project_id = local.effective_project_id
  name       = local.effective_bucket_name
}

resource "stackit_objectstorage_credential" "static" {
  count                = var.setup_workload ? 1 : 0
  project_id           = local.effective_project_id
  credentials_group_id = stackit_objectstorage_credentials_group.static[0].credentials_group_id
}

resource "stackit_cdn_distribution" "static" {
  count      = var.setup_workload ? 1 : 0
  project_id = local.effective_project_id

  config = {
    backend = {
      type       = "bucket"
      bucket_url = stackit_objectstorage_bucket.static[0].url_path_style
      region     = var.region
      credentials = {
        access_key_id     = stackit_objectstorage_credential.static[0].access_key
        secret_access_key = stackit_objectstorage_credential.static[0].secret_access_key
      }
    }
    regions           = var.cdn_regions
    blocked_countries = []
  }
}

resource "stackit_network" "static" {
  count            = var.setup_workload ? 1 : 0
  project_id       = local.effective_project_id
  name             = var.network_name
  ipv4_prefix      = var.network_prefix
  ipv4_nameservers = ["1.1.1.1"]
  routed           = true
}

resource "stackit_network_interface" "target" {
  count      = var.setup_workload ? 1 : 0
  project_id = local.effective_project_id
  network_id = stackit_network.static[0].network_id
}

resource "stackit_server" "target" {
  count             = var.setup_workload ? 1 : 0
  project_id        = local.effective_project_id
  name              = var.target_server_name
  machine_type      = var.server_machine_type
  availability_zone = var.server_availability_zone
  keypair_name      = var.server_keypair_name != "" ? var.server_keypair_name : null

  boot_volume = {
    source_type = "image"
    source_id   = var.server_image_id
    size        = 20
  }

  network_interfaces = [
    stackit_network_interface.target[0].network_interface_id
  ]

  user_data = local.webserver_user_data
}

resource "stackit_public_ip" "lb" {
  count      = var.setup_workload ? 1 : 0
  project_id = local.effective_project_id

  lifecycle {
    ignore_changes = [network_interface_id]
  }
}

resource "stackit_loadbalancer" "static" {
  count            = var.setup_workload ? 1 : 0
  project_id       = local.effective_project_id
  name             = var.loadbalancer_name
  plan_id          = var.loadbalancer_plan_id
  external_address = stackit_public_ip.lb[0].ip

  target_pools = [
    {
      name        = "static-target-pool"
      target_port = 80
      targets = [
        {
          display_name = stackit_server.target[0].name
          ip           = stackit_network_interface.target[0].ipv4
        }
      ]
      active_health_check = {
        healthy_threshold   = 10
        interval            = "3s"
        interval_jitter     = "3s"
        timeout             = "3s"
        unhealthy_threshold = 10
      }
    }
  ]

  listeners = [
    {
      display_name = "http-listener"
      port         = 80
      protocol     = "PROTOCOL_TCP"
      target_pool  = "static-target-pool"
      tcp = {
        idle_timeout = "90s"
      }
    }
  ]

  networks = [
    {
      network_id = stackit_network.static[0].network_id
      role       = "ROLE_LISTENERS_AND_TARGETS"
    }
  ]

  options = local.lb_options
}
