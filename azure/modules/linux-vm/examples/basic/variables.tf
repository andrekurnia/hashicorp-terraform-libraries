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

variable "ssh_public_key" {
  description = "OpenSSH public key authorized on the VM. Replace the placeholder with the contents of your own .pub file."
  type        = string
  default     = "ssh-ed25519 PLACEHOLDER_REPLACE_WITH_YOUR_PUBLIC_KEY you@example.com"

  validation {
    condition     = can(regex("^ssh-(ed25519|rsa) [A-Za-z0-9+/=_]+( .*)?$", var.ssh_public_key))
    error_message = "ssh_public_key must be an OpenSSH public key starting with ssh-ed25519 or ssh-rsa."
  }
}

variable "create_public_ip" {
  description = "Attach a public IP to the VM. Keep false to stay private; true requires allowed_ssh_cidrs for SSH."
  type        = bool
  default     = false
}

variable "allowed_ssh_cidrs" {
  description = "Source CIDRs allowed to reach TCP 22. Empty means no inbound rules."
  type        = list(string)
  default     = []

  validation {
    condition     = alltrue([for c in var.allowed_ssh_cidrs : can(cidrhost(c, 0))])
    error_message = "Every allowed_ssh_cidrs entry must be a valid IPv4 CIDR block."
  }
}
