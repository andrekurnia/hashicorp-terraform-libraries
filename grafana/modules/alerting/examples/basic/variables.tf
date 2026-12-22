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
  description = "Short project identifier used to derive names."
  type        = string
  default     = "demo"
}

variable "environment" {
  description = "Deployment environment. One of dev, staging or prod."
  type        = string
  default     = "dev"
}

variable "name_prefix" {
  description = "Short prefix used to derive names."
  type        = string
  default     = "acme-demo"
}

variable "datasource_uid" {
  description = "UID of an existing Prometheus data source queried by the rule."
  type        = string
  default     = "prometheus"

  validation {
    condition     = can(regex("^[A-Za-z0-9_-]{1,40}$", var.datasource_uid))
    error_message = "datasource_uid must be 1-40 letters, digits, underscores or hyphens."
  }
}

variable "oncall_email" {
  description = "Recipient for the sample email contact point."
  type        = string
  default     = "oncall@example.com"

  validation {
    condition     = can(regex("^[^@\\s]+@[^@\\s]+\\.[^@\\s]+$", var.oncall_email))
    error_message = "oncall_email must look like an email address."
  }
}
