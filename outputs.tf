output "project_id" {
  value       = local.effective_project_id
  description = "The STACKIT project ID used for provisioning."
}

output "purpose_message" {
  value       = var.webserver_message
  description = "Purpose message for the static-webserver example."
}

output "bucket_name" {
  value       = var.setup_workload ? stackit_objectstorage_bucket.static[0].name : null
  description = "Object Storage bucket used as CDN origin."
}

output "cdn_distribution_id" {
  value       = var.setup_workload ? stackit_cdn_distribution.static[0].distribution_id : null
  description = "CDN distribution ID."
}

output "cdn_managed_domain" {
  value       = var.setup_workload ? stackit_cdn_distribution.static[0].domains[0].name : null
  description = "Managed domain of the CDN distribution."
}

output "static_web_url" {
  value       = var.setup_workload ? "https://${stackit_cdn_distribution.static[0].domains[0].name}/index.html" : null
  description = "Public HTTPS URL of the static page via CDN."
}

output "loadbalancer_external_ip" {
  value       = var.setup_workload ? stackit_loadbalancer.static[0].external_address : null
  description = "External IP address of the load balancer."
}

output "observability_instance_id" {
  value       = var.setup_observability ? stackit_observability_instance.platform[0].instance_id : null
  description = "Observability instance ID."
}
