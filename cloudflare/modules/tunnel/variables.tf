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
  description = "Short prefix used to derive the tunnel name."
  type        = string

  validation {
    condition     = can(regex("^[a-z][a-z0-9-]{1,22}$", var.name_prefix))
    error_message = "name_prefix must be 2-23 characters: lowercase letters, digits and hyphens, starting with a letter."
  }
}

variable "tunnel_suffix" {
  description = "Suffix appended to the derived tunnel name."
  type        = string
  default     = "tunnel"

  validation {
    condition     = can(regex("^[a-z][a-z0-9-]{0,20}[a-z0-9]$", var.tunnel_suffix))
    error_message = "tunnel_suffix must be 2-22 characters: lowercase letters, digits and hyphens."
  }
}

variable "account_id" {
  description = "Cloudflare account ID that owns the tunnel."
  type        = string

  validation {
    condition     = can(regex("^[0-9a-f]{32}$", var.account_id))
    error_message = "account_id must be the 32-character hexadecimal Cloudflare account ID."
  }
}

variable "tunnel_secret" {
  description = "Base64-encoded 32-byte secret shared with cloudflared. Generate with `openssl rand -base64 32`; never commit a real value."
  type        = string
  sensitive   = true

  validation {
    condition     = length(var.tunnel_secret) >= 32 && var.tunnel_secret != "changeme"
    error_message = "tunnel_secret must be a real base64 secret of at least 32 characters; generate one with openssl rand -base64 32."
  }
}

variable "ingress_rules" {
  description = "Public hostnames and the local origin services they map to, for example hostname app.example.com to service http://localhost:8080."
  type = list(object({
    hostname = string
    service  = string
  }))

  validation {
    condition     = length(var.ingress_rules) > 0
    error_message = "ingress_rules must contain at least one hostname to service mapping."
  }

  validation {
    condition = alltrue([
      for r in var.ingress_rules : can(regex("^([a-z0-9]([a-z0-9-]*[a-z0-9])?\\.)+[a-z]{2,}$", r.hostname)) && can(regex("^(https?://[^\\s]+|ssh://[^\\s]+|rdp://[^\\s]+|tcp://[^\\s]+)$", r.service))
    ])
    error_message = "Each ingress rule needs a lowercase hostname and a service URL such as http://localhost:8080."
  }
}

variable "manage_dns" {
  description = "Create proxied CNAME records for every ingress hostname pointing at the tunnel."
  type        = bool
  default     = true
}

variable "zone_id" {
  description = "Cloudflare zone ID used for the tunnel CNAME records. Required when manage_dns is true."
  type        = string
  default     = null

  validation {
    condition     = var.zone_id == null || can(regex("^[0-9a-f]{32}$", var.zone_id))
    error_message = "zone_id must be the 32-character hexadecimal Cloudflare zone ID when set."
  }
}
