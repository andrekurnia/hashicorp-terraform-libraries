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
  description = "Short prefix used to derive the record name."
  type        = string
  default     = "acme-demo"
}

variable "zone_id" {
  description = "Cloudflare zone ID that owns the record. Replace with your own 32-character hex zone ID."
  type        = string
  default     = "00000000000000000000000000000000"

  validation {
    condition     = can(regex("^[0-9a-f]{32}$", var.zone_id))
    error_message = "zone_id must be the 32-character hexadecimal Cloudflare zone ID."
  }
}

variable "record_content" {
  description = "IPv4 address the record points to. Use a documentation address only for planning."
  type        = string
  default     = "203.0.113.10"
}
