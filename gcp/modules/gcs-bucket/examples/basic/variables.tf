variable "project" {
  description = "GCP project ID to deploy into. Replace the placeholder with your own project ID."
  type        = string
  default     = "example-project"

  validation {
    condition     = can(regex("^[a-z][a-z0-9-]{4,28}[a-z0-9]$", var.project))
    error_message = "project must be a GCP project ID: 6-30 lowercase letters, digits or hyphens, starting with a letter and not ending with a hyphen."
  }
}

variable "region" {
  description = "Default GCP region for the provider."
  type        = string
  default     = "us-central1"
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
  description = "Globally unique lowercase prefix for the bucket name. Change it because bucket names are worldwide unique."
  type        = string
  default     = "acme-demo"

  validation {
    condition     = can(regex("^[a-z][a-z0-9-]{1,28}$", var.name_prefix))
    error_message = "name_prefix must be 2-29 characters: lowercase letters, digits and hyphens, starting with a letter."
  }
}

variable "location" {
  description = "Bucket location: US, EU or a region such as us-central1."
  type        = string
  default     = "US"

  validation {
    condition     = can(regex("^[A-Za-z0-9-]+$", var.location))
    error_message = "location must be a GCP bucket location such as US, EU or us-central1."
  }
}
