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
  description = "Short lowercase prefix used to derive VM, NIC, NSG and public IP names: <name_prefix>-<environment>-<vm_suffix>."
  type        = string

  validation {
    condition     = can(regex("^[a-z][a-z0-9-]{1,20}$", var.name_prefix))
    error_message = "name_prefix must be 2-21 characters: lowercase letters, digits and hyphens, starting with a letter."
  }
}

variable "location" {
  description = "Azure region for the virtual machine."
  type        = string
  default     = "eastus"

  validation {
    condition     = can(regex("^[a-z0-9]+$", var.location))
    error_message = "location must be a short Azure region name such as eastus or westeurope."
  }
}

variable "resource_group_name" {
  description = "Resource group that owns the virtual machine and its network attachments."
  type        = string
}

variable "vm_suffix" {
  description = "Suffix distinguishing several VMs sharing one name_prefix (for example app, web, worker)."
  type        = string
  default     = "app"

  validation {
    condition     = can(regex("^[a-z0-9][a-z0-9-]{0,14}$", var.vm_suffix))
    error_message = "vm_suffix must be 1-15 characters of lowercase letters, digits and hyphens."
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

variable "admin_username" {
  description = "Local administrator user name. Password login is disabled; only the supplied SSH public key is accepted."
  type        = string
  default     = "azureuser"

  validation {
    condition     = can(regex("^[a-z][a-z0-9_-]{1,31}$", var.admin_username))
    error_message = "admin_username must start with a lowercase letter and be 2-32 characters of lowercase letters, digits, underscores and hyphens."
  }
}

variable "ssh_public_key" {
  description = "SSH public key authorized for admin_username (for example the contents of ~/.ssh/id_ed25519.pub). Never pass a private key."
  type        = string

  validation {
    condition     = can(regex("^ssh-(ed25519|rsa) [A-Za-z0-9+/=_]+( .*)?$", var.ssh_public_key))
    error_message = "ssh_public_key must be an OpenSSH public key starting with ssh-ed25519 or ssh-rsa."
  }
}

variable "subnet_id" {
  description = "Subnet resource ID the network interface attaches to."
  type        = string
}

variable "create_public_ip" {
  description = "Attach a Standard static public IP. Off by default; keep off when using Bastion, VPN or a load balancer."
  type        = bool
  default     = false
}

variable "allowed_ssh_cidrs" {
  description = "Source CIDRs allowed to reach TCP 22. Empty by default (no SSH rule at all); use /32 CIDRs of known addresses."
  type        = list(string)
  default     = []

  validation {
    condition     = alltrue([for c in var.allowed_ssh_cidrs : can(cidrhost(c, 0))])
    error_message = "Every allowed_ssh_cidrs entry must be a valid IPv4 CIDR block."
  }
}

variable "image_publisher" {
  description = "Image publisher."
  type        = string
  default     = "Canonical"
}

variable "image_offer" {
  description = "Image offer."
  type        = string
  default     = "0001-com-ubuntu-server-jammy"
}

variable "image_sku" {
  description = "Image SKU. The default is Ubuntu 22.04 LTS generation 2, required for Trusted Launch."
  type        = string
  default     = "22_04-lts-gen2"
}

variable "image_version" {
  description = "Image version, latest by default."
  type        = string
  default     = "latest"
}

variable "os_disk_size_gb" {
  description = "OS disk size in GiB."
  type        = number
  default     = 30

  validation {
    condition     = var.os_disk_size_gb >= 30 && var.os_disk_size_gb <= 4096
    error_message = "os_disk_size_gb must be between 30 and 4096."
  }
}

variable "tags" {
  description = "Additional tags merged last; keys here override the standard project, environment and managed_by values."
  type        = map(string)
  default     = {}
}
