variable "project" {
  description = "GCP project ID that owns the bucket. Also written to the project label."
  type        = string

  validation {
    condition     = can(regex("^[a-z][a-z0-9-]{4,28}[a-z0-9]$", var.project))
    error_message = "project must be a GCP project ID: 6-30 lowercase letters, digits or hyphens, starting with a letter and not ending with a hyphen."
  }
}

variable "environment" {
  description = "Deployment environment. One of dev, staging or prod."
  type        = string

  validation {
    condition     = contains(["dev", "staging", "prod"], var.environment)
    error_message = "environment must be one of: dev, staging, prod."
  }
}

variable "name_prefix" {
  description = "Globally unique lowercase prefix used to derive the bucket name: <name_prefix>-<environment>-<bucket_suffix>."
  type        = string

  validation {
    condition     = can(regex("^[a-z][a-z0-9-]{1,28}$", var.name_prefix))
    error_message = "name_prefix must be 2-29 characters: lowercase letters, digits and hyphens, starting with a letter."
  }
}

variable "bucket_suffix" {
  description = "Suffix appended to the derived bucket name so one prefix can own several buckets."
  type        = string
  default     = "data"

  validation {
    condition     = can(regex("^[a-z0-9][a-z0-9-]{0,20}$", var.bucket_suffix))
    error_message = "bucket_suffix must be 1-21 characters of lowercase letters, digits and hyphens."
  }
}

variable "location" {
  description = "Bucket location: a multi-region such as US or EU, or a region such as us-central1."
  type        = string
  default     = "US"

  validation {
    condition     = can(regex("^[A-Za-z0-9-]+$", var.location))
    error_message = "location must be a GCP bucket location such as US, EU or us-central1."
  }
}

variable "storage_class" {
  description = "Default storage class for objects."
  type        = string
  default     = "STANDARD"

  validation {
    condition     = contains(["STANDARD", "NEARLINE", "COLDLINE", "ARCHIVE"], var.storage_class)
    error_message = "storage_class must be one of: STANDARD, NEARLINE, COLDLINE, ARCHIVE."
  }
}

variable "versioning_enabled" {
  description = "Keep every object version. Keep true for data you must be able to recover."
  type        = bool
  default     = true
}

variable "kms_key_name" {
  description = "Optional Cloud KMS key resource name for CMEK encryption. When null, Google-managed encryption is used."
  type        = string
  default     = null
}

variable "delete_archived_versions" {
  description = "Delete noncurrent (archived) object versions automatically. Only enable when versioning history does not need to be kept."
  type        = bool
  default     = false
}

variable "labels" {
  description = "Additional labels merged last; keys here override the standard project, environment and managed_by values."
  type        = map(string)
  default     = {}
}
