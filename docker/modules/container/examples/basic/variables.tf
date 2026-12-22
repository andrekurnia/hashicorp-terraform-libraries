variable "docker_host" {
  description = "Docker daemon endpoint. Use unix:///var/run/docker.sock on Linux and macOS, or npipe:////./pipe/docker_engine on Windows."
  type        = string
  default     = "unix:///var/run/docker.sock"
}

variable "project" {
  description = "Short project identifier."
  type        = string
  default     = "demo"
}

variable "environment" {
  description = "Deployment environment. One of dev, staging or prod."
  type        = string
  default     = "dev"
}

variable "name_prefix" {
  description = "Short prefix used to derive the network and container names."
  type        = string
  default     = "acme-demo"
}

variable "host_port" {
  description = "Host port published for the nginx container."
  type        = number
  default     = 8080

  validation {
    condition     = var.host_port >= 1024 && var.host_port <= 65535
    error_message = "host_port must be between 1024 and 65535."
  }
}
