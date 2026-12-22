variable "project" {
  description = "Short project identifier."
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
  description = "Short prefix used to derive the record and ruleset names."
  type        = string
  default     = "acme-demo"

  validation {
    condition     = can(regex("^[a-z][a-z0-9-]{1,22}$", var.name_prefix))
    error_message = "name_prefix must be 2-23 characters: lowercase letters, digits and hyphens, starting with a letter."
  }
}

variable "zone_id" {
  description = "Cloudflare zone ID to harden. Replace with your own 32-character hex zone ID."
  type        = string
  default     = "00000000000000000000000000000000"

  validation {
    condition     = can(regex("^[0-9a-f]{32}$", var.zone_id))
    error_message = "zone_id must be the 32-character hexadecimal Cloudflare zone ID."
  }
}

variable "record_name" {
  description = "Record name relative to the zone, for example app."
  type        = string
  default     = "app"

  validation {
    condition     = can(regex("^[a-z0-9]([a-z0-9-]*[a-z0-9])?$", var.record_name))
    error_message = "record_name must be a lowercase DNS label."
  }
}

variable "origin_ip" {
  description = "Origin IPv4 address the proxied record points to. 203.0.113.10 is a documentation address."
  type        = string
  default     = "203.0.113.10"

  validation {
    condition     = can(regex("^([0-9]{1,3}\\.){3}[0-9]{1,3}$", var.origin_ip))
    error_message = "origin_ip must be an IPv4 address."
  }
}
