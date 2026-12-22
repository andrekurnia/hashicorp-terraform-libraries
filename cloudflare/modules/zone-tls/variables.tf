variable "zone_id" {
  description = "Cloudflare zone ID whose TLS and HTTPS settings are managed."
  type        = string

  validation {
    condition     = can(regex("^[0-9a-f]{32}$", var.zone_id))
    error_message = "zone_id must be the 32-character hexadecimal Cloudflare zone ID."
  }
}

variable "ssl_mode" {
  description = "Zone SSL mode. strict requires a valid certificate on the origin; full encrypts without validating it."
  type        = string
  default     = "strict"

  validation {
    condition     = contains(["strict", "full"], var.ssl_mode)
    error_message = "ssl_mode must be one of: strict, full."
  }
}

variable "min_tls_version" {
  description = "Minimum TLS version accepted for visitors."
  type        = string
  default     = "1.2"

  validation {
    condition     = contains(["1.2", "1.3"], var.min_tls_version)
    error_message = "min_tls_version must be one of: 1.2, 1.3."
  }
}

variable "tls_1_3_enabled" {
  description = "Enable TLS 1.3 for the zone."
  type        = bool
  default     = true
}

variable "always_use_https" {
  description = "Redirect every HTTP request to HTTPS at the edge."
  type        = bool
  default     = true
}

variable "hsts_max_age" {
  description = "HSTS max-age in seconds sent by strict transport security headers."
  type        = number
  default     = 31536000

  validation {
    condition     = var.hsts_max_age >= 0 && var.hsts_max_age <= 31536000
    error_message = "hsts_max_age must be between 0 and 31536000 seconds."
  }
}

variable "hsts_include_subdomains" {
  description = "Apply HSTS to every subdomain of the zone."
  type        = bool
  default     = true
}

variable "hsts_preload" {
  description = "Emit the preload directive for browser HSTS preload lists. Only enable when every subdomain is HTTPS-only."
  type        = bool
  default     = true
}
