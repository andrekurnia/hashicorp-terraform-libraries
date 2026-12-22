variable "project" {
  description = "Short project identifier used to derive alert object names and the project label."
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
  description = "Short prefix used to derive alert object names."
  type        = string

  validation {
    condition     = can(regex("^[a-z][a-z0-9-]{1,22}$", var.name_prefix))
    error_message = "name_prefix must be 2-23 characters: lowercase letters, digits and hyphens, starting with a letter."
  }
}

variable "alert_suffix" {
  description = "Suffix appended to the alert object names: <name_prefix>-<environment>-<alert_suffix>."
  type        = string
  default     = "oncall"

  validation {
    condition     = can(regex("^[a-z][a-z0-9-]{0,20}[a-z0-9]$", var.alert_suffix))
    error_message = "alert_suffix must be lowercase letters, digits and hyphens and end with a letter or digit."
  }
}

variable "folder_uid" {
  description = "UID of the Grafana folder that holds the rule group, for example from the grafana/folder-dashboard module."
  type        = string

  validation {
    condition     = can(regex("^[A-Za-z0-9_-]{1,40}$", var.folder_uid))
    error_message = "folder_uid must be 1-40 letters, digits, underscores or hyphens."
  }
}

variable "datasource_uid" {
  description = "UID of the Prometheus data source queried by the alert rule."
  type        = string

  validation {
    condition     = can(regex("^[A-Za-z0-9_-]{1,40}$", var.datasource_uid))
    error_message = "datasource_uid must be 1-40 letters, digits, underscores or hyphens."
  }
}

variable "query_expression" {
  description = "PromQL expression evaluated by the rule, for example up == 0."
  type        = string
  default     = "up == 0"

  validation {
    condition     = length(trimspace(var.query_expression)) > 0 && length(var.query_expression) <= 500
    error_message = "query_expression must be between 1 and 500 characters."
  }
}

variable "threshold_value" {
  description = "Threshold the query result must exceed for the rule to fire."
  type        = number
  default     = 0
}

variable "for_duration" {
  description = "How long the condition must hold before firing, for example 5m or 1h."
  type        = string
  default     = "5m"

  validation {
    condition     = can(regex("^[0-9]+[smh]$", var.for_duration))
    error_message = "for_duration must be a whole number followed by s, m or h, for example 5m."
  }
}

variable "interval_seconds" {
  description = "Evaluation interval of the rule group in seconds, between 30 and 3600."
  type        = number
  default     = 60

  validation {
    condition     = var.interval_seconds >= 30 && var.interval_seconds <= 3600 && floor(var.interval_seconds) == var.interval_seconds
    error_message = "interval_seconds must be a whole number between 30 and 3600."
  }
}

variable "email_addresses" {
  description = "Recipient addresses for the email contact point. Use placeholders such as oncall@example.com in examples."
  type        = list(string)

  validation {
    condition     = length(var.email_addresses) > 0 && length(var.email_addresses) <= 10
    error_message = "email_addresses must contain between 1 and 10 addresses."
  }

  validation {
    condition     = alltrue([for address in var.email_addresses : can(regex("^[^@\\s]+@[^@\\s]+\\.[^@\\s]+$", address))])
    error_message = "Each entry in email_addresses must look like an email address."
  }
}

variable "labels" {
  description = "Extra labels attached to the alert rule."
  type        = map(string)
  default     = {}
}
