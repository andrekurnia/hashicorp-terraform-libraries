variable "project" {
  description = "Short project identifier."
  type        = string
  default     = "demo"
}

variable "environment" {
  description = "Deployment environment. One of dev, staging or prod."
  type        = string
  default     = "dev"
}

variable "name_prefix" {
  description = "Short prefix used to derive the ruleset name."
  type        = string
  default     = "acme-demo"
}

variable "zone_id" {
  description = "Cloudflare zone ID that owns the ruleset. Replace with your own 32-character hex zone ID."
  type        = string
  default     = "00000000000000000000000000000000"

  validation {
    condition     = can(regex("^[0-9a-f]{32}$", var.zone_id))
    error_message = "zone_id must be the 32-character hexadecimal Cloudflare zone ID."
  }
}
