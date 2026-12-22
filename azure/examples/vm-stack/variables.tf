variable "project" {
  description = "Short project identifier applied to every tag."
  type        = string
  default     = "demo"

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
  description = "Short lowercase prefix for every derived resource name."
  type        = string
  default     = "acme-demo"

  validation {
    condition     = can(regex("^[a-z][a-z0-9-]{1,20}$", var.name_prefix))
    error_message = "name_prefix must be 2-21 characters: lowercase letters, digits and hyphens, starting with a letter."
  }
}

variable "location" {
  description = "Azure region to deploy into."
  type        = string
  default     = "eastus"

  validation {
    condition     = can(regex("^[a-z0-9]+$", var.location))
    error_message = "location must be a short Azure region name such as eastus or westeurope."
  }
}

variable "admin_username" {
  description = "Local administrator user name on the VM."
  type        = string
  default     = "azureuser"

  validation {
    condition     = can(regex("^[a-z][a-z0-9_-]{1,31}$", var.admin_username))
    error_message = "admin_username must start with a lowercase letter and be 2-32 characters of lowercase letters, digits, underscores and hyphens."
  }
}

variable "ssh_public_key" {
  description = "OpenSSH public key authorized on the VM. Required: replace the placeholder with your own public key."
  type        = string

  validation {
    condition     = can(regex("^ssh-(ed25519|rsa) [A-Za-z0-9+/=_]+( .*)?$", var.ssh_public_key))
    error_message = "ssh_public_key must be an OpenSSH public key starting with ssh-ed25519 or ssh-rsa."
  }
}

variable "vm_size" {
  description = "Azure VM size."
  type        = string
  default     = "Standard_B1s"

  validation {
    condition     = can(regex("^Standard_[A-Za-z0-9_]+$", var.vm_size))
    error_message = "vm_size must be a Standard_* VM size such as Standard_B1s or Standard_D2s_v5."
  }
}

variable "vnet_address_space" {
  description = "Address space for the VNet."
  type        = list(string)
  default     = ["10.30.0.0/16"]

  validation {
    condition     = length(var.vnet_address_space) > 0 && alltrue([for c in var.vnet_address_space : can(cidrhost(c, 0))])
    error_message = "vnet_address_space must contain at least one valid IPv4 CIDR block."
  }
}

variable "app_subnet_prefix" {
  description = "Address prefix of the app subnet that holds the VM."
  type        = string
  default     = "10.30.1.0/24"

  validation {
    condition     = can(cidrhost(var.app_subnet_prefix, 0))
    error_message = "app_subnet_prefix must be a valid IPv4 CIDR block."
  }
}

variable "create_public_ip" {
  description = "Attach a Standard static public IP to the VM. Off by default; set true together with allowed_ssh_cidrs to reach it over SSH."
  type        = bool
  default     = false
}

variable "allowed_ssh_cidrs" {
  description = "Source CIDRs allowed to reach TCP 22 on the VM. Empty by default (no SSH rule)."
  type        = list(string)
  default     = []

  validation {
    condition     = alltrue([for c in var.allowed_ssh_cidrs : can(cidrhost(c, 0))])
    error_message = "Every allowed_ssh_cidrs entry must be a valid IPv4 CIDR block."
  }
}
