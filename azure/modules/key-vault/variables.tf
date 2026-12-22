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
  description = "Short lowercase prefix used to derive the globally unique vault name: <name_prefix>-<environment>-kv, truncated to 24 characters."
  type        = string

  validation {
    condition     = can(regex("^[a-z][a-z0-9-]{1,20}$", var.name_prefix))
    error_message = "name_prefix must be 2-21 characters: lowercase letters, digits and hyphens, starting with a letter."
  }
}

variable "location" {
  description = "Azure region for the key vault."
  type        = string
  default     = "eastus"

  validation {
    condition     = can(regex("^[a-z0-9]+$", var.location))
    error_message = "location must be a short Azure region name such as eastus or westeurope."
  }
}

variable "resource_group_name" {
  description = "Resource group that owns the key vault."
  type        = string
}

variable "tenant_id" {
  description = "Microsoft Entra tenant ID that owns the vault. When null, the tenant of the current provider credentials is used."
  type        = string
  default     = null

  validation {
    condition     = var.tenant_id == null || can(regex("^[0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12}$", var.tenant_id))
    error_message = "tenant_id must be null or a lowercase UUID."
  }
}

variable "sku_name" {
  description = "Key vault SKU."
  type        = string
  default     = "standard"

  validation {
    condition     = contains(["standard", "premium"], var.sku_name)
    error_message = "sku_name must be standard or premium."
  }
}

variable "purge_protection_enabled" {
  description = "Block permanent deletion during the soft-delete window. Keep true for production; note that an enabled vault cannot be purged until the window expires."
  type        = bool
  default     = true
}

variable "soft_delete_retention_days" {
  description = "Days deleted vaults and objects remain recoverable (7-90)."
  type        = number
  default     = 90

  validation {
    condition     = var.soft_delete_retention_days >= 7 && var.soft_delete_retention_days <= 90
    error_message = "soft_delete_retention_days must be between 7 and 90."
  }
}

variable "public_network_access_enabled" {
  description = "Allow access from public networks. Off by default; access goes through private endpoints or the allowed network rules below."
  type        = bool
  default     = false
}

variable "default_action" {
  description = "Action when a request does not match any network rule: Deny or Allow."
  type        = string
  default     = "Deny"

  validation {
    condition     = contains(["Deny", "Allow"], var.default_action)
    error_message = "default_action must be Deny or Allow."
  }
}

variable "allowed_ip_ranges" {
  description = "Public IPv4 CIDR ranges allowed through the firewall when default_action is Deny, for example an office or admin jump range."
  type        = list(string)
  default     = []

  validation {
    condition     = alltrue([for c in var.allowed_ip_ranges : can(cidrhost(c, 0))])
    error_message = "Every allowed_ip_ranges entry must be a valid IPv4 CIDR block."
  }
}

variable "secret_reader_object_ids" {
  description = "Entra ID object IDs (users, groups or service principals) granted the Key Vault Secrets User role on the vault. RBAC is always enabled."
  type        = list(string)
  default     = []

  validation {
    condition     = alltrue([for id in var.secret_reader_object_ids : can(regex("^[0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12}$", id))])
    error_message = "secret_reader_object_ids entries must be lowercase UUIDs."
  }
}

variable "tags" {
  description = "Additional tags merged last; keys here override the standard project, environment and managed_by values."
  type        = map(string)
  default     = {}
}
