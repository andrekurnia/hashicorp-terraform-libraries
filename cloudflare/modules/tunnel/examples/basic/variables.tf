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
  description = "Short prefix used to derive the tunnel name."
  type        = string
  default     = "acme-demo"
}

variable "account_id" {
  description = "Cloudflare account ID. Replace with your own 32-character hex account ID."
  type        = string
  default     = "00000000000000000000000000000000"

  validation {
    condition     = can(regex("^[0-9a-f]{32}$", var.account_id))
    error_message = "account_id must be the 32-character hexadecimal Cloudflare account ID."
  }
}

variable "tunnel_secret" {
  description = "Base64-encoded 32-byte tunnel secret generated with `openssl rand -base64 32`."
  type        = string
  sensitive   = true
}

variable "origin_service" {
  description = "Local service URL the tunnel forwards traffic to."
  type        = string
  default     = "http://localhost:8080"

  validation {
    condition     = can(regex("^https?://[^\\s]+$", var.origin_service))
    error_message = "origin_service must be an http:// or https:// URL."
  }
}
