variable "project" {
  description = "Short project identifier applied to every label set."
  type        = string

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
  description = "Short prefix used to derive the container name."
  type        = string

  validation {
    condition     = can(regex("^[a-z][a-z0-9-]{1,22}$", var.name_prefix))
    error_message = "name_prefix must be 2-23 characters: lowercase letters, digits and hyphens, starting with a letter."
  }
}

variable "container_suffix" {
  description = "Suffix appended to the derived container name."
  type        = string
  default     = "app"

  validation {
    condition     = can(regex("^[a-z][a-z0-9-]{0,20}[a-z0-9]$", var.container_suffix))
    error_message = "container_suffix must be 2-22 characters: lowercase letters, digits and hyphens."
  }
}

variable "image" {
  description = "Container image including an explicit tag, for example nginx:1.27-alpine."
  type        = string

  validation {
    condition     = can(regex("^[^\\s]+:[^\\s]+$", var.image))
    error_message = "image must include an explicit tag, for example nginx:1.27-alpine."
  }
}

variable "restart_policy" {
  description = "Docker restart policy. One of no, always, on-failure or unless-stopped."
  type        = string
  default     = "unless-stopped"

  validation {
    condition     = contains(["no", "always", "on-failure", "unless-stopped"], var.restart_policy)
    error_message = "restart_policy must be one of: no, always, on-failure, unless-stopped."
  }
}

variable "ports" {
  description = "Published TCP ports as internal container port to external host port pairs."
  type = list(object({
    internal = number
    external = number
  }))
  default = []

  validation {
    condition = alltrue([
      for p in var.ports : p.internal >= 1 && p.internal <= 65535 && p.external >= 1 && p.external <= 65535
    ])
    error_message = "Every port pair must use numbers between 1 and 65535."
  }
}

variable "env" {
  description = "Plain environment variables passed to the container. Use Docker secrets or an external store for sensitive values."
  type        = map(string)
  default     = {}
}

variable "networks" {
  description = "Names of existing Docker networks the container joins."
  type        = list(string)
  default     = []
}

variable "mounts" {
  description = "Bind mounts from a host path into the container."
  type = list(object({
    host_path      = string
    container_path = string
    read_only      = optional(bool, false)
  }))
  default = []
}

variable "healthcheck" {
  description = "Optional container healthcheck. test is a Docker HEALTHCHECK command such as [\"CMD-SHELL\", \"curl -fsS http://127.0.0.1/ || exit 1\"]."
  type = object({
    test         = list(string)
    interval     = optional(string, "30s")
    timeout      = optional(string, "5s")
    retries      = optional(number, 3)
    start_period = optional(string, "10s")
  })
  default = null

  validation {
    condition     = var.healthcheck == null || length(var.healthcheck.test) > 0
    error_message = "healthcheck.test must contain at least one element when a healthcheck is set."
  }
}

variable "memory_limit_mb" {
  description = "Container memory limit in megabytes. 0 leaves the container unlimited."
  type        = number
  default     = 0

  validation {
    condition     = var.memory_limit_mb >= 0 && var.memory_limit_mb <= 65536
    error_message = "memory_limit_mb must be between 0 and 65536."
  }
}

variable "labels" {
  description = "Extra Docker labels merged last; keys here override the standard values."
  type        = map(string)
  default     = {}
}
