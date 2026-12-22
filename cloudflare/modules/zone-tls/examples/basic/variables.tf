variable "zone_id" {
  description = "Cloudflare zone ID to harden. Replace with your own 32-character hex zone ID."
  type        = string
  default     = "00000000000000000000000000000000"

  validation {
    condition     = can(regex("^[0-9a-f]{32}$", var.zone_id))
    error_message = "zone_id must be the 32-character hexadecimal Cloudflare zone ID."
  }
}
