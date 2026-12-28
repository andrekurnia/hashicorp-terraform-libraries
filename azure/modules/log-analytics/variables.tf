variable "project" {
  description = "Short project identifier applied to every tag."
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
  description = "Short lowercase prefix used to derive the workspace name: <name_prefix>-<environment>-law."
  type        = string

  validation {
    condition     = can(regex("^[a-z][a-z0-9-]{1,22}$", var.name_prefix))
    error_message = "name_prefix must be 2-23 characters: lowercase letters, digits and hyphens, starting with a letter."
  }
}

variable "location" {
  description = "Azure region for the workspace, for example eastus or westeurope."
  type        = string
  default     = "eastus"

  validation {
    condition     = can(regex("^[a-z0-9]+$", var.location))
    error_message = "location must be a short Azure region name such as eastus or westeurope."
  }
}

variable "resource_group_name" {
  description = "Existing resource group that holds the workspace."
  type        = string

  validation {
    condition     = can(regex("^[A-Za-z0-9._()-]{1,90}$", var.resource_group_name))
    error_message = "resource_group_name must be 1-90 characters of letters, digits, dots, underscores, parentheses and hyphens."
  }
}

variable "sku" {
  description = "Workspace pricing tier: PerGB2018 (default pay-as-you-go), CapacityReservation or Standalone."
  type        = string
  default     = "PerGB2018"

  validation {
    condition     = contains(["PerGB2018", "CapacityReservation", "Standalone"], var.sku)
    error_message = "sku must be one of: PerGB2018, CapacityReservation, Standalone."
  }
}

variable "retention_in_days" {
  description = "Data retention in days. 30 is the minimum; up to 730 is supported on PerGB2018."
  type        = number
  default     = 30

  validation {
    condition     = var.retention_in_days >= 30 && var.retention_in_days <= 730
    error_message = "retention_in_days must be between 30 and 730."
  }
}

variable "daily_quota_gb" {
  description = "Daily ingestion cap in GB. -1 means no cap; set a positive cap such as 5 to bound cost."
  type        = number
  default     = -1

  validation {
    condition     = var.daily_quota_gb == -1 || (var.daily_quota_gb >= 0.1 && var.daily_quota_gb <= 5000)
    error_message = "daily_quota_gb must be -1 (unlimited) or between 0.1 and 5000 GB."
  }
}

variable "internet_ingestion_enabled" {
  description = "Allow agents to ingest over the public internet. Off by default; use private link scopes or private endpoints in production."
  type        = bool
  default     = false
}

variable "internet_query_enabled" {
  description = "Allow queries over the public internet. Off by default; query through private endpoints or Azure Arc."
  type        = bool
  default     = false
}

variable "local_authentication_disabled" {
  description = "Disable shared-key authentication so only Entra ID identities can query or ingest. Keep true unless a legacy agent requires shared keys."
  type        = bool
  default     = true
}

variable "tags" {
  description = "Additional tags merged last; keys here override the standard project, environment and managed_by values."
  type        = map(string)
  default     = {}
}
