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
  description = "Short prefix used to derive the service account, role and binding names."
  type        = string

  validation {
    condition     = can(regex("^[a-z][a-z0-9-]{1,22}$", var.name_prefix))
    error_message = "name_prefix must be 2-23 characters: lowercase letters, digits and hyphens, starting with a letter."
  }
}

variable "namespace" {
  description = "Existing namespace that holds the service account, Role and RoleBinding."
  type        = string

  validation {
    condition     = can(regex("^[a-z0-9]([a-z0-9-]*[a-z0-9])?$", var.namespace))
    error_message = "namespace must be a valid Kubernetes DNS label."
  }
}

variable "account_suffix" {
  description = "DNS label appended to the derived identity name."
  type        = string
  default     = "app"

  validation {
    condition     = can(regex("^[a-z][a-z0-9-]{0,20}[a-z0-9]$", var.account_suffix))
    error_message = "account_suffix must be a lowercase DNS label of 2-22 characters."
  }
}

variable "role_rules" {
  description = "Rules granted by the namespaced Role. Each rule lists api_groups, resources and verbs."
  type = list(object({
    api_groups = list(string)
    resources  = list(string)
    verbs      = list(string)
  }))

  validation {
    condition     = length(var.role_rules) > 0
    error_message = "role_rules must contain at least one rule."
  }
}

variable "labels" {
  description = "Extra labels merged last; keys here override the standard values."
  type        = map(string)
  default     = {}
}
