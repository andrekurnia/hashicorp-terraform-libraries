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
  description = "Short lowercase prefix used to derive VNet, subnet and NSG names: <name_prefix>-<environment>-<suffix>."
  type        = string

  validation {
    condition     = can(regex("^[a-z][a-z0-9-]{1,20}$", var.name_prefix))
    error_message = "name_prefix must be 2-21 characters: lowercase letters, digits and hyphens, starting with a letter."
  }
}

variable "location" {
  description = "Azure region for the network resources."
  type        = string
  default     = "eastus"

  validation {
    condition     = can(regex("^[a-z0-9]+$", var.location))
    error_message = "location must be a short Azure region name such as eastus or westeurope."
  }
}

variable "resource_group_name" {
  description = "Resource group that owns the VNet, subnets and NSGs."
  type        = string
}

variable "vnet_address_space" {
  description = "Address spaces for the virtual network."
  type        = list(string)
  default     = ["10.20.0.0/16"]

  validation {
    condition     = length(var.vnet_address_space) > 0 && alltrue([for c in var.vnet_address_space : can(cidrhost(c, 0))])
    error_message = "vnet_address_space must contain at least one valid IPv4 CIDR block."
  }
}

variable "subnets" {
  description = "Subnets keyed by short name. Each subnet gets its own NSG; nsg_rules are keyed by rule name and must use unique priorities within the subnet."
  type = map(object({
    address_prefixes  = list(string)
    service_endpoints = optional(list(string), [])
    nsg_rules = optional(map(object({
      priority                   = number
      direction                  = optional(string, "Inbound")
      access                     = optional(string, "Allow")
      protocol                   = string
      source_port_range          = optional(string, "*")
      destination_port_range     = optional(string, "*")
      source_address_prefix      = optional(string, "*")
      destination_address_prefix = optional(string, "*")
    })), {})
  }))

  validation {
    condition     = length(var.subnets) > 0 && alltrue([for s in values(var.subnets) : length(s.address_prefixes) > 0 && alltrue([for p in s.address_prefixes : can(cidrhost(p, 0))])])
    error_message = "subnets must contain at least one subnet and every subnet needs valid address_prefixes."
  }

  validation {
    condition = alltrue([
      for s in values(var.subnets) : alltrue([
        for r in values(s.nsg_rules) : r.priority >= 100 && r.priority <= 4096 && contains(["Inbound", "Outbound"], r.direction) && contains(["Allow", "Deny"], r.access)
      ])
    ])
    error_message = "Each NSG rule needs priority 100-4096, direction Inbound or Outbound and access Allow or Deny."
  }

  validation {
    condition = alltrue([
      for s in values(var.subnets) : length([for r in values(s.nsg_rules) : r.priority]) == length(distinct([for r in values(s.nsg_rules) : r.priority]))
    ])
    error_message = "NSG rule priorities must be unique within each subnet."
  }
}

variable "tags" {
  description = "Additional tags merged last; keys here override the standard project, environment and managed_by values."
  type        = map(string)
  default     = {}
}
