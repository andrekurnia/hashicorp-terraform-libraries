variable "project" {
  description = "Short project identifier used to derive the folder title."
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
  description = "Short prefix used to derive the folder title."
  type        = string

  validation {
    condition     = can(regex("^[a-z][a-z0-9-]{1,22}$", var.name_prefix))
    error_message = "name_prefix must be 2-23 characters: lowercase letters, digits and hyphens, starting with a letter."
  }
}

variable "folder_suffix" {
  description = "Suffix appended to the folder title: <name_prefix>-<environment>-<folder_suffix>."
  type        = string
  default     = "dashboards"

  validation {
    condition     = can(regex("^[a-z][a-z0-9-]{0,20}[a-z0-9]$", var.folder_suffix))
    error_message = "folder_suffix must be lowercase letters, digits and hyphens and end with a letter or digit."
  }
}

variable "title" {
  description = "Explicit folder title. Null derives <name_prefix>-<environment>-<folder_suffix>."
  type        = string
  default     = null

  validation {
    condition     = var.title == null || (length(trimspace(var.title)) > 0 && length(var.title) <= 140)
    error_message = "title must be between 1 and 140 characters when set."
  }
}

variable "dashboards" {
  description = "Map of dashboard key to dashboard JSON document. Each JSON document becomes one grafana_dashboard in the folder."
  type        = map(string)
  default     = {}

  validation {
    condition     = alltrue([for key, doc in var.dashboards : can(regex("^[a-z0-9][a-z0-9-]{0,39}$", key))])
    error_message = "Each dashboard key must be lowercase letters, digits and hyphens, at most 40 characters."
  }

  validation {
    condition     = alltrue([for doc in values(var.dashboards) : can(jsondecode(doc))])
    error_message = "Each dashboard value must be a valid JSON document."
  }
}
