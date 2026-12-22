variable "project" {
  description = "Short project identifier applied to every tag."
  type        = string

  validation {
    condition     = can(regex("^[a-z][a-z0-9-]{1,20}$", var.project))
    error_message = "project must be 2-21 characters: lowercase letters, digits and hyphens, starting with a letter."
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
    condition     = can(regex("^[a-z][a-z0-9-]{1,30}$", var.name_prefix))
    error_message = "name_prefix must be 2-31 characters: lowercase letters, digits and hyphens, starting with a letter."
  }
}

variable "bucket_suffix" {
  description = "Suffix appended to the derived bucket name so one name_prefix can own several buckets (for example data, logs, backups)."
  type        = string
  default     = "data"

  validation {
    condition     = can(regex("^[a-z0-9][a-z0-9-]{0,20}$", var.bucket_suffix))
    error_message = "bucket_suffix must be 1-21 characters of lowercase letters, digits and hyphens."
  }
}

variable "versioning_enabled" {
  description = "Enable object versioning. Keep true for data you must be able to recover."
  type        = bool
  default     = true
}

variable "kms_key_arn" {
  description = "Optional customer-managed KMS key ARN for SSE-KMS. When null, SSE-S3 (AES256) is used."
  type        = string
  default     = null

  validation {
    condition     = var.kms_key_arn == null || can(regex("^arn:aws[a-z-]*:kms:[a-z0-9-]+:[0-9]{12}:key/.+$", var.kms_key_arn))
    error_message = "kms_key_arn must be null or a valid KMS key ARN."
  }
}

variable "lifecycle_expire_noncurrent_days" {
  description = "Number of days after which noncurrent object versions are permanently deleted."
  type        = number
  default     = 90

  validation {
    condition     = var.lifecycle_expire_noncurrent_days >= 1
    error_message = "lifecycle_expire_noncurrent_days must be at least 1."
  }
}

variable "lifecycle_abort_incomplete_days" {
  description = "Number of days after which incomplete multipart uploads are aborted."
  type        = number
  default     = 7

  validation {
    condition     = var.lifecycle_abort_incomplete_days >= 1
    error_message = "lifecycle_abort_incomplete_days must be at least 1."
  }
}

variable "force_destroy" {
  description = "Allow terraform destroy to delete a non-empty bucket. Keep false for anything holding real data."
  type        = bool
  default     = false
}

variable "tags" {
  description = "Additional tags merged last; keys here override the standard project, environment and managed_by values."
  type        = map(string)
  default     = {}
}
