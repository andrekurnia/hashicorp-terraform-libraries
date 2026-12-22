variable "project" {
  description = "Short project identifier."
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
  description = "Short prefix used to derive the custom ruleset name."
  type        = string

  validation {
    condition     = can(regex("^[a-z][a-z0-9-]{1,22}$", var.name_prefix))
    error_message = "name_prefix must be 2-23 characters: lowercase letters, digits and hyphens, starting with a letter."
  }
}

variable "zone_id" {
  description = "Cloudflare zone ID that owns the custom firewall ruleset."
  type        = string

  validation {
    condition     = can(regex("^[0-9a-f]{32}$", var.zone_id))
    error_message = "zone_id must be the 32-character hexadecimal Cloudflare zone ID."
  }
}

variable "rules" {
  description = "Custom firewall rules evaluated in order against matching requests."
  type = list(object({
    description = string
    expression  = string
    action      = string
    enabled     = optional(bool, true)
  }))

  validation {
    condition     = length(var.rules) > 0
    error_message = "rules must contain at least one custom firewall rule."
  }

  validation {
    condition     = alltrue([for r in var.rules : contains(["block", "managed_challenge", "js_challenge", "log"], r.action)])
    error_message = "Every rule action must be one of: block, managed_challenge, js_challenge, log."
  }

  validation {
    condition     = alltrue([for r in var.rules : length(trimspace(r.description)) > 0 && length(trimspace(r.expression)) > 0])
    error_message = "Every rule needs a description and a Cloudflare filter expression."
  }
}
