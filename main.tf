resource "local_file" "index_html" {
  count    = var.setup_workload ? 1 : 0
  content  = "<html><body><h1>${var.webserver_message}</h1></body></html>"
  filename = "${path.module}/index.html"
}

resource "null_resource" "static_deployment" {
  count = var.setup_workload ? 1 : 0

  triggers = {
    content = local_file.index_html[0].content
  }

  provisioner "local-exec" {
    command = "echo 'Deploying static content...' && cat index.html"
  }
}
