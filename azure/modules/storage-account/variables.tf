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
  description = "Short lowercase prefix used to derive the globally unique account name: alphanumeric characters of <name_prefix><environment><storage_suffix>, truncated to 24."
  type        = string

  validation {
    condition     = can(regex("^[a-z][a-z0-9-]{1,22}$", var.name_prefix))
    error_message = "name_prefix must be 2-23 characters: lowercase letters, digits and hyphens, starting with a letter."
  }
}

variable "storage_suffix" {
  description = "Lowercase alphanumeric suffix for the account name, for example sa or data."
  type        = string
  default     = "sa"

  validation {
    condition     = can(regex("^[a-z0-9]{1,8}$", var.storage_suffix))
    error_message = "storage_suffix must be 1-8 lowercase letters or digits."
  }
}

variable "location" {
  description = "Azure region for the storage account."
  type        = string
  default     = "eastus"

  validation {
    condition     = can(regex("^[a-z0-9]+$", var.location))
    error_message = "location must be a short Azure region name such as eastus or westeurope."
  }
}

variable "resource_group_name" {
  description = "Resource group that owns the storage account."
  type        = string
}

variable "account_tier" {
  description = "Performance tier of the storage account."
  type        = string
  default     = "Standard"

  validation {
    condition     = contains(["Standard", "Premium"], var.account_tier)
    error_message = "account_tier must be Standard or Premium."
  }
}

variable "account_replication_type" {
  description = "Replication strategy: LRS, ZRS, GRS, GZRS, RAGRS or RAGZRS."
  type        = string
  default     = "LRS"

  validation {
    condition     = contains(["LRS", "ZRS", "GRS", "GZRS", "RAGRS", "RAGZRS"], var.account_replication_type)
    error_message = "account_replication_type must be one of: LRS, ZRS, GRS, GZRS, RAGRS, RAGZRS."
  }
}

variable "blob_versioning_enabled" {
  description = "Enable blob versioning for point-in-time recovery."
  type        = bool
  default     = true
}

variable "blob_delete_retention_days" {
  description = "Days soft-deleted blobs are retained."
  type        = number
  default     = 7

  validation {
    condition     = var.blob_delete_retention_days >= 1 && var.blob_delete_retention_days <= 365
    error_message = "blob_delete_retention_days must be between 1 and 365."
  }
}

variable "public_network_access_enabled" {
  description = "Allow access from public networks. Off by default; reach the account via private endpoint or service endpoint instead."
  type        = bool
  default     = false
}

variable "shared_access_key_enabled" {
  description = "Allow shared-key (account key) authorization. Off by default so clients must use Entra ID (OAuth) identities."
  type        = bool
  default     = false
}

variable "containers" {
  description = "Blob containers to create, keyed by container name. Containers are always private; access_type only accepts private."
  type = map(object({
    access_type = optional(string, "private")
  }))
  default = {}

  validation {
    condition     = alltrue([for name in keys(var.containers) : can(regex("^[a-z0-9][a-z0-9-]{1,61}[a-z0-9]$", name))])
    error_message = "Container names must be 3-63 characters of lowercase letters, digits and hyphens, starting and ending alphanumeric."
  }

  validation {
    condition     = alltrue([for c in values(var.containers) : c.access_type == "private"])
    error_message = "Containers must stay private: access_type can only be \"private\"."
  }
}

variable "tags" {
  description = "Additional tags merged last; keys here override the standard project, environment and managed_by values."
  type        = map(string)
  default     = {}
}
