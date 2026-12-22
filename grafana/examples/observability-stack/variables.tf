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
  description = "Short project identifier recorded in names."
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
  description = "Short prefix used to derive data source, folder and alert names."
  type        = string
  default     = "acme-obs"

  validation {
    condition     = can(regex("^[a-z][a-z0-9-]{1,22}$", var.name_prefix))
    error_message = "name_prefix must be 2-23 characters: lowercase letters, digits and hyphens, starting with a letter."
  }
}

variable "prometheus_url" {
  description = "Prometheus URL reachable from the Grafana server, for example http://prometheus.monitoring.svc:9090."
  type        = string
  default     = "http://prometheus.monitoring.svc:9090"

  validation {
    condition     = can(regex("^https?://[^\\s]+$", var.prometheus_url))
    error_message = "prometheus_url must be an http:// or https:// URL without spaces."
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
