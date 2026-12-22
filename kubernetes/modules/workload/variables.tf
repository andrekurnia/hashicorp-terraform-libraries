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
  description = "Short prefix used to derive the Deployment and Service names."
  type        = string

  validation {
    condition     = can(regex("^[a-z][a-z0-9-]{1,22}$", var.name_prefix))
    error_message = "name_prefix must be 2-23 characters: lowercase letters, digits and hyphens, starting with a letter."
  }
}

variable "namespace" {
  description = "Existing namespace that holds the Deployment and Service."
  type        = string

  validation {
    condition     = can(regex("^[a-z0-9]([a-z0-9-]*[a-z0-9])?$", var.namespace))
    error_message = "namespace must be a valid Kubernetes DNS label."
  }
}

variable "workload_suffix" {
  description = "DNS label appended to the derived workload name."
  type        = string
  default     = "app"

  validation {
    condition     = can(regex("^[a-z][a-z0-9-]{0,20}[a-z0-9]$", var.workload_suffix))
    error_message = "workload_suffix must be a lowercase DNS label of 2-22 characters."
  }
}

variable "image" {
  description = "Container image including an explicit tag. Defaults to an unprivileged nginx that listens on 8080."
  type        = string
  default     = "nginxinc/nginx-unprivileged:1.27-alpine"

  validation {
    condition     = can(regex("^[^\\s]+:[A-Za-z0-9._-]+$", var.image))
    error_message = "image must include an explicit tag, for example nginxinc/nginx-unprivileged:1.27-alpine."
  }
}

variable "replicas" {
  description = "Desired number of pod replicas."
  type        = number
  default     = 2

  validation {
    condition     = var.replicas >= 1 && var.replicas <= 50 && floor(var.replicas) == var.replicas
    error_message = "replicas must be a whole number between 1 and 50."
  }
}

variable "container_port" {
  description = "Port the container listens on."
  type        = number
  default     = 8080

  validation {
    condition     = var.container_port >= 1 && var.container_port <= 65535
    error_message = "container_port must be between 1 and 65535."
  }
}

variable "service_port" {
  description = "Port exposed by the Service."
  type        = number
  default     = 80

  validation {
    condition     = var.service_port >= 1 && var.service_port <= 65535
    error_message = "service_port must be between 1 and 65535."
  }
}

variable "service_type" {
  description = "Service type. One of ClusterIP, NodePort or LoadBalancer."
  type        = string
  default     = "ClusterIP"

  validation {
    condition     = contains(["ClusterIP", "NodePort", "LoadBalancer"], var.service_type)
    error_message = "service_type must be one of: ClusterIP, NodePort, LoadBalancer."
  }
}

variable "env_vars" {
  description = "Plain environment variables added to the container. Use Secrets for anything sensitive."
  type        = map(string)
  default     = {}
}

variable "cpu_request" {
  description = "CPU request for the container."
  type        = string
  default     = "100m"
}

variable "cpu_limit" {
  description = "CPU limit for the container."
  type        = string
  default     = "500m"
}

variable "memory_request" {
  description = "Memory request for the container."
  type        = string
  default     = "128Mi"
}

variable "memory_limit" {
  description = "Memory limit for the container."
  type        = string
  default     = "256Mi"
}

variable "read_only_root_filesystem" {
  description = "Mount the container root filesystem read-only. Keep true unless the image must write outside /tmp."
  type        = bool
  default     = true
}

variable "labels" {
  description = "Extra labels merged last; keys here override the standard values."
  type        = map(string)
  default     = {}
}
