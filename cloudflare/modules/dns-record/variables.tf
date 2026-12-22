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
  description = "Short prefix used to derive the record name when record_name is null."
  type        = string

  validation {
    condition     = can(regex("^[a-z][a-z0-9-]{1,22}$", var.name_prefix))
    error_message = "name_prefix must be 2-23 characters: lowercase letters, digits and hyphens, starting with a letter."
  }
}

variable "zone_id" {
  description = "Cloudflare zone ID that owns the record."
  type        = string

  validation {
    condition     = can(regex("^[0-9a-f]{32}$", var.zone_id))
    error_message = "zone_id must be the 32-character hexadecimal Cloudflare zone ID."
  }
}

variable "record_name" {
  description = "Record name relative to the zone, or a fully qualified name, or \"@\" for the apex. Null derives <name_prefix>-<environment>."
  type        = string
  default     = null

  validation {
    condition = var.record_name == null || var.record_name == "@" || can(regex(
      "^([a-z0-9]([a-z0-9-]*[a-z0-9])?\\.)*[a-z0-9]([a-z0-9-]*[a-z0-9])?(\\.[a-z0-9]([a-z0-9-]*[a-z0-9])?)*$",
      var.record_name,
    ))
    error_message = "record_name must be \"@\", a relative label such as app, or a fully qualified hostname."
  }
}

variable "type" {
  description = "DNS record type. One of A, AAAA, CNAME, TXT or MX."
  type        = string
  default     = "A"

  validation {
    condition     = contains(["A", "AAAA", "CNAME", "TXT", "MX"], var.type)
    error_message = "type must be one of: A, AAAA, CNAME, TXT, MX."
  }
}

variable "content" {
  description = "Record value: an IPv4 or IPv6 address, a CNAME target, or text for TXT and MX records."
  type        = string

  validation {
    condition     = length(trimspace(var.content)) > 0
    error_message = "content must not be empty."
  }
}

variable "proxied" {
  description = "Route traffic through the Cloudflare proxy. Only valid for A, AAAA and CNAME records."
  type        = bool
  default     = true
}

variable "ttl" {
  description = "Time to live in seconds. 1 means automatic; proxied records must use 1."
  type        = number
  default     = 1

  validation {
    condition     = var.ttl == 1 || (var.ttl >= 60 && var.ttl <= 86400)
    error_message = "ttl must be 1 (automatic) or between 60 and 86400 seconds."
  }
}

variable "priority" {
  description = "Record priority, required for MX records and ignored otherwise."
  type        = number
  default     = null

  validation {
    condition     = var.priority == null || (var.priority >= 0 && var.priority <= 65535)
    error_message = "priority must be between 0 and 65535."
  }
}

variable "comment" {
  description = "Comment stored with the record in Cloudflare."
  type        = string
  default     = "Managed by Terraform"
}
