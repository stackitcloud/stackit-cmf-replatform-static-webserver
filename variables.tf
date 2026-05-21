variable "project_id" {
  type        = string
  description = "The STACKIT project ID."
  default     = null
}

variable "parent_container_id" {
  type        = string
  description = "Optional parent container ID used to create a new project when project_id is not set."
  default     = null
}

variable "project_name" {
  type        = string
  description = "Project name used when creating a new project."
  default     = "cmf-static-webserver"
}

variable "project_owner_email" {
  type        = string
  description = "Optional owner email used when creating a new project."
  default     = null
}

variable "region" {
  type        = string
  description = "STACKIT region used by the provider."
  default     = "eu01"
}

variable "enable_beta_resources" {
  type        = bool
  description = "Enable beta resources (required for CDN)."
  default     = true
}

variable "service_account_key_path" {
  type        = string
  description = "Optional path to STACKIT service account key JSON used for provider authentication."
  default     = null
}

variable "setup_project" {
  type    = bool
  default = true
}

variable "setup_observability" {
  type    = bool
  default = true
}

variable "setup_database" {
  type    = bool
  default = false
}

variable "setup_workload" {
  type    = bool
  default = true
}

variable "setup_loadgen" {
  type    = bool
  default = false
}

variable "setup_dns" {
  type    = bool
  default = false
}

variable "webserver_message" {
  type    = string
  default = "Hello from STACKIT CMF Static Webserver!"
}

variable "objectstorage_bucket_name" {
  type        = string
  description = "Optional Object Storage bucket name for static assets. If null, a unique name is derived from the project ID."
  default     = null
}

variable "objectstorage_credentials_group_name" {
  type        = string
  description = "Object Storage credentials group name."
  default     = "cmf-static-content-credentials"
}

variable "cdn_regions" {
  type        = list(string)
  description = "Regions where CDN content is distributed."
  default     = ["EU", "US"]
}

variable "network_name" {
  type        = string
  description = "Network name for LB and target server."
  default     = "cmf-static-network"
}

variable "network_prefix" {
  type        = string
  description = "IPv4 prefix for the network."
  default     = "192.168.40.0/25"
}

variable "loadbalancer_name" {
  type        = string
  description = "Name of the load balancer."
  default     = "cmf-static-lb"
}

variable "loadbalancer_plan_id" {
  type        = string
  description = "STACKIT load balancer plan ID."
  default     = "p10"
}

variable "target_server_name" {
  type        = string
  description = "Name of the target server behind the load balancer."
  default     = "cmf-static-target"
}

variable "server_image_id" {
  type        = string
  description = "Image ID for the target server boot volume."
  default     = "939249d1-6f48-4ab7-929b-95170728311a"
}

variable "server_machine_type" {
  type        = string
  description = "Machine flavor for the target server."
  default     = "g2i.1"
}

variable "server_availability_zone" {
  type        = string
  description = "Availability zone for the target server."
  default     = "eu01-1"
}

variable "server_keypair_name" {
  type        = string
  description = "Optional existing keypair for server access."
  default     = ""
}

variable "observability_name" {
  type        = string
  description = "Name of the Observability instance."
  default     = "cmf-static-observability"
}

variable "observability_plan_name" {
  type        = string
  description = "STACKIT Observability plan name."
  default     = "Observability-Starter-EU01"
}
