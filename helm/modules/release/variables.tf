variable "project" {
  description = "Short project identifier recorded in the release values."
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
  description = "Short prefix used to derive the Helm release name."
  type        = string

  validation {
    condition     = can(regex("^[a-z][a-z0-9-]{1,22}$", var.name_prefix))
    error_message = "name_prefix must be 2-23 characters: lowercase letters, digits and hyphens, starting with a letter."
  }
}

variable "release_suffix" {
  description = "DNS label appended to the derived release name."
  type        = string
  default     = "app"

  validation {
    condition     = can(regex("^[a-z][a-z0-9-]{0,20}[a-z0-9]$", var.release_suffix))
    error_message = "release_suffix must be a lowercase DNS label of 2-22 characters."
  }
}

variable "namespace" {
  description = "Namespace the release is installed into. Created when create_namespace is true."
  type        = string

  validation {
    condition     = can(regex("^[a-z0-9]([a-z0-9-]*[a-z0-9])?$", var.namespace))
    error_message = "namespace must be a valid Kubernetes DNS label."
  }
}

variable "chart" {
  description = "Chart name inside the repository, or a local path when repository is empty."
  type        = string

  validation {
    condition     = length(trimspace(var.chart)) > 0
    error_message = "chart must not be empty."
  }
}

variable "repository" {
  description = "Helm chart repository URL. Leave empty only for a local chart path."
  type        = string
  default     = "https://charts.example.com"

  validation {
    condition     = var.repository == "" || can(regex("^https://", var.repository))
    error_message = "repository must be empty or an https:// URL."
  }
}

variable "chart_version" {
  description = "Exact chart version to install. Floating versions make applies non-reproducible."
  type        = string

  validation {
    condition     = length(trimspace(var.chart_version)) > 0
    error_message = "chart_version must not be empty; pin an exact chart version."
  }
}

variable "values" {
  description = "Additional YAML values documents merged over the chart defaults."
  type        = list(string)
  default     = []
}

variable "set_values" {
  description = "Individual chart values set with Helm --set semantics. type is string, int, bool or auto."
  type = list(object({
    name  = string
    value = string
    type  = optional(string, "string")
  }))
  default = []

  validation {
    condition     = alltrue([for s in var.set_values : contains(["string", "int", "bool", "auto"], s.type)])
    error_message = "Every set_values entry type must be one of: string, int, bool, auto."
  }
}

variable "create_namespace" {
  description = "Create the namespace if it does not exist."
  type        = bool
  default     = true
}

variable "atomic" {
  description = "Roll back the release on a failed install or upgrade."
  type        = bool
  default     = true
}

variable "wait" {
  description = "Wait until pods, PVCs and services of the release are ready."
  type        = bool
  default     = true
}

variable "timeout" {
  description = "Seconds to wait for the release to become ready."
  type        = number
  default     = 300

  validation {
    condition     = var.timeout >= 60 && var.timeout <= 3600
    error_message = "timeout must be between 60 and 3600 seconds."
  }
}

variable "max_history" {
  description = "Number of release revisions kept in cluster history."
  type        = number
  default     = 5

  validation {
    condition     = var.max_history >= 1 && var.max_history <= 20
    error_message = "max_history must be between 1 and 20."
  }
}
