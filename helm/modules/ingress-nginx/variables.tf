variable "project" {
  description = "Short project identifier."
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
  description = "Short prefix used to derive the release and namespace names."
  type        = string

  validation {
    condition     = can(regex("^[a-z][a-z0-9-]{1,22}$", var.name_prefix))
    error_message = "name_prefix must be 2-23 characters: lowercase letters, digits and hyphens, starting with a letter."
  }
}

variable "namespace" {
  description = "Namespace for the ingress controller. Defaults to <name_prefix>-<environment>-ingress."
  type        = string
  default     = null

  validation {
    condition     = var.namespace == null || can(regex("^[a-z0-9]([a-z0-9-]*[a-z0-9])?$", var.namespace))
    error_message = "namespace must be a valid Kubernetes DNS label when set."
  }
}

variable "ingress_class_name" {
  description = "IngressClass created by the controller and referenced by Ingress objects."
  type        = string
  default     = "nginx"

  validation {
    condition     = can(regex("^[a-z][a-z0-9-]{0,20}$", var.ingress_class_name))
    error_message = "ingress_class_name must be lowercase letters, digits and hyphens, starting with a letter."
  }
}

variable "controller_replicas" {
  description = "Number of ingress controller replicas."
  type        = number
  default     = 2

  validation {
    condition     = var.controller_replicas >= 1 && var.controller_replicas <= 20 && floor(var.controller_replicas) == var.controller_replicas
    error_message = "controller_replicas must be a whole number between 1 and 20."
  }
}

variable "metrics_enabled" {
  description = "Expose Prometheus metrics from the controller."
  type        = bool
  default     = true
}

variable "chart_version" {
  description = "Exact ingress-nginx chart version to install."
  type        = string
  default     = "4.11.3"
}

variable "wait" {
  description = "Wait until the controller pods and service are ready."
  type        = bool
  default     = true
}

variable "timeout" {
  description = "Seconds to wait for the release to become ready."
  type        = number
  default     = 600

  validation {
    condition     = var.timeout >= 60 && var.timeout <= 3600
    error_message = "timeout must be between 60 and 3600 seconds."
  }
}
