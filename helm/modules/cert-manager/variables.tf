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
  description = "Namespace for cert-manager. Defaults to <name_prefix>-<environment>-cert-manager."
  type        = string
  default     = null

  validation {
    condition     = var.namespace == null || can(regex("^[a-z0-9]([a-z0-9-]*[a-z0-9])?$", var.namespace))
    error_message = "namespace must be a valid Kubernetes DNS label when set."
  }
}

variable "install_crds" {
  description = "Install the cert-manager CustomResourceDefinitions with the chart."
  type        = bool
  default     = true
}

variable "controller_replicas" {
  description = "Number of cert-manager controller replicas."
  type        = number
  default     = 1

  validation {
    condition     = var.controller_replicas >= 1 && var.controller_replicas <= 10 && floor(var.controller_replicas) == var.controller_replicas
    error_message = "controller_replicas must be a whole number between 1 and 10."
  }
}

variable "chart_version" {
  description = "Exact cert-manager chart version to install."
  type        = string
  default     = "v1.16.2"
}

variable "wait" {
  description = "Wait until the controller pods are ready."
  type        = bool
  default     = true
}

variable "timeout" {
  description = "Seconds to wait for the release to become ready."
  type        = number
  default     = 300

  validation {
    condition     = var.timeout >= 60 && var.timeout <= 3600
    error_message = "timeout must be between 60 and 3600 seconds."
  }
}
