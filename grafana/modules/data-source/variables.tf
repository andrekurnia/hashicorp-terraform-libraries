variable "project" {
  description = "Short project identifier used to derive the data source name."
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
  description = "Short prefix used to derive the data source name."
  type        = string

  validation {
    condition     = can(regex("^[a-z][a-z0-9-]{1,22}$", var.name_prefix))
    error_message = "name_prefix must be 2-23 characters: lowercase letters, digits and hyphens, starting with a letter."
  }
}

variable "datasource_suffix" {
  description = "Suffix appended to the data source name: <name_prefix>-<environment>-<datasource_suffix>."
  type        = string
  default     = "prometheus"

  validation {
    condition     = can(regex("^[a-z][a-z0-9-]{0,20}[a-z0-9]$", var.datasource_suffix))
    error_message = "datasource_suffix must be lowercase letters, digits and hyphens and end with a letter or digit."
  }
}

variable "type" {
  description = "Grafana data source type identifier."
  type        = string

  validation {
    condition     = contains(["prometheus", "loki", "tempo", "influxdb", "graphite", "postgres", "mysql"], var.type)
    error_message = "type must be one of: prometheus, loki, tempo, influxdb, graphite, postgres, mysql."
  }
}

variable "url" {
  description = "URL of the data source as reachable from the Grafana server, for example http://prometheus.monitoring.svc:9090."
  type        = string

  validation {
    condition     = can(regex("^https?://[^\\s]+$", var.url))
    error_message = "url must be an http:// or https:// URL without spaces."
  }
}

variable "access_mode" {
  description = "How Grafana reaches the data source. One of proxy or browser."
  type        = string
  default     = "proxy"

  validation {
    condition     = contains(["proxy", "browser"], var.access_mode)
    error_message = "access_mode must be one of: proxy, browser."
  }
}

variable "json_data" {
  description = "Flat map of data source JSON settings, for example { httpMethod = \"POST\", timeInterval = \"15s\" }."
  type        = map(string)
  default     = {}
}

variable "is_default" {
  description = "Make this the default data source for new panels."
  type        = bool
  default     = false
}
