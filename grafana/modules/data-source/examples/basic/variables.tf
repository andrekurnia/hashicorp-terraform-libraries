variable "grafana_url" {
  description = "Base URL of the Grafana instance, for example http://localhost:3000."
  type        = string
  default     = "http://localhost:3000"

  validation {
    condition     = can(regex("^https?://[^\\s]+$", var.grafana_url))
    error_message = "grafana_url must be an http:// or https:// URL without spaces."
  }
}

variable "grafana_auth" {
  description = "Service account token with organisation Admin rights. Never commit a real token."
  type        = string
  sensitive   = true

  validation {
    condition     = length(var.grafana_auth) > 0 && var.grafana_auth != "changeme"
    error_message = "grafana_auth must be a real service account token, not the placeholder."
  }
}

variable "project" {
  description = "Short project identifier used to derive the data source name."
  type        = string
  default     = "demo"
}

variable "environment" {
  description = "Deployment environment. One of dev, staging or prod."
  type        = string
  default     = "dev"
}

variable "name_prefix" {
  description = "Short prefix used to derive the data source name."
  type        = string
  default     = "acme-demo"
}
