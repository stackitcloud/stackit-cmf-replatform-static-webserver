variable "project_id" {
  type        = string
  description = "The STACKIT project ID."
}

variable "setup_project" {
  type    = bool
  default = true
}

variable "setup_observability" {
  type    = bool
  default = false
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
