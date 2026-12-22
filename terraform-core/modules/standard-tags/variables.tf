variable "project" {
  description = "Short project identifier applied to every tag set."
  type        = string

  validation {
    condition     = can(regex("^[a-z][a-z0-9-]{1,20}$", var.project))
    error_message = "project must be 2-21 characters: lowercase letters, digits and hyphens, starting with a letter."
  }
}

variable "environment" {
  description = "Deployment environment. One of dev, staging or prod."
  type        = string

  validation {
    condition     = contains(["dev", "staging", "prod"], var.environment)
    error_message = "environment must be one of: dev, staging, prod."
  }
}

variable "name_prefix" {
  description = "Short prefix used to derive resource names across providers."
  type        = string

  validation {
    condition     = can(regex("^[a-z][a-z0-9-]{1,22}$", var.name_prefix))
    error_message = "name_prefix must be 2-23 characters: lowercase letters, digits and hyphens, starting with a letter."
  }
}

variable "owner" {
  description = "Team or person accountable for the resources. Left out of the tag map when empty."
  type        = string
  default     = ""
}

variable "cost_center" {
  description = "Cost centre or budget code charged for the resources. Left out of the tag map when empty."
  type        = string
  default     = ""
}

variable "extra_tags" {
  description = "Additional tags merged last. Keys here override the standard project, environment and managed_by values."
  type        = map(string)
  default     = {}
}
