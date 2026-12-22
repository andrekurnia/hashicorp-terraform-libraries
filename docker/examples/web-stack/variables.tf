variable "docker_host" {
  description = "Docker daemon endpoint. Use unix:///var/run/docker.sock on Linux and macOS, or npipe:////./pipe/docker_engine on Windows."
  type        = string
  default     = "unix:///var/run/docker.sock"
}

variable "project" {
  description = "Short project identifier."
  type        = string
  default     = "demo"

  validation {
    condition     = can(regex("^[a-z][a-z0-9-]{1,20}$", var.project))
    error_message = "project must be 2-21 characters: lowercase letters, digits and hyphens, starting with a letter."
  }
}

variable "environment" {
  description = "Deployment environment. One of dev, staging or prod."
  type        = string
  default     = "dev"

  validation {
    condition     = contains(["dev", "staging", "prod"], var.environment)
    error_message = "environment must be one of: dev, staging, prod."
  }
}

variable "name_prefix" {
  description = "Short prefix used to derive network and container names."
  type        = string
  default     = "acme-demo"

  validation {
    condition     = can(regex("^[a-z][a-z0-9-]{1,22}$", var.name_prefix))
    error_message = "name_prefix must be 2-23 characters: lowercase letters, digits and hyphens, starting with a letter."
  }
}

variable "web_port" {
  description = "Host port published for the nginx container."
  type        = number
  default     = 8080

  validation {
    condition     = var.web_port >= 1024 && var.web_port <= 65535
    error_message = "web_port must be between 1024 and 65535."
  }
}
