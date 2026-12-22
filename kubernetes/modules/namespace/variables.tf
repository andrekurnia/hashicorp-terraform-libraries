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
  description = "Short prefix used to derive the namespace name."
  type        = string

  validation {
    condition     = can(regex("^[a-z][a-z0-9-]{1,22}$", var.name_prefix))
    error_message = "name_prefix must be 2-23 characters: lowercase letters, digits and hyphens, starting with a letter."
  }
}

variable "namespace_suffix" {
  description = "DNS label appended to the namespace name."
  type        = string
  default     = "app"

  validation {
    condition     = can(regex("^[a-z][a-z0-9-]{0,20}[a-z0-9]$", var.namespace_suffix))
    error_message = "namespace_suffix must be a lowercase DNS label of 2-22 characters."
  }
}

variable "annotations" {
  description = "Optional metadata annotations placed on the namespace."
  type        = map(string)
  default     = {}
}

variable "resource_quota_hard" {
  description = "Hard limits for a ResourceQuota in the namespace. Empty map disables the quota."
  type        = map(string)
  default     = {}
}

variable "limit_range_defaults" {
  description = "Default container limits and requests for a LimitRange in the namespace. Empty map disables it."
  type        = map(string)
  default     = {}
}

variable "labels" {
  description = "Extra labels merged last; keys here override the standard values."
  type        = map(string)
  default     = {}
}
