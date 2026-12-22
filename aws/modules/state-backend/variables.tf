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
  description = "Suffix for the state bucket: <name_prefix>-<environment>-<bucket_suffix>."
  type        = string
  default     = "tfstate"

  validation {
    condition     = can(regex("^[a-z0-9][a-z0-9-]{0,20}$", var.bucket_suffix))
    error_message = "bucket_suffix must be 1-21 characters of lowercase letters, digits and hyphens."
  }
}

variable "lock_table_suffix" {
  description = "Suffix for the DynamoDB lock table: <name_prefix>-<environment>-<lock_table_suffix>."
  type        = string
  default     = "tfstate-lock"

  validation {
    condition     = can(regex("^[a-z0-9][a-z0-9-]{0,20}$", var.lock_table_suffix))
    error_message = "lock_table_suffix must be 1-21 characters of lowercase letters, digits and hyphens."
  }
}

variable "kms_key_arn" {
  description = "Optional customer-managed KMS key ARN used for the state bucket and the lock table. When null, AWS managed keys are used."
  type        = string
  default     = null

  validation {
    condition     = var.kms_key_arn == null || can(regex("^arn:aws[a-z-]*:kms:[a-z0-9-]+:[0-9]{12}:key/.+$", var.kms_key_arn))
    error_message = "kms_key_arn must be null or a valid KMS key ARN."
  }
}

variable "lifecycle_expire_noncurrent_days" {
  description = "Days after which noncurrent state versions are permanently deleted."
  type        = number
  default     = 365

  validation {
    condition     = var.lifecycle_expire_noncurrent_days >= 1
    error_message = "lifecycle_expire_noncurrent_days must be at least 1."
  }
}

variable "tags" {
  description = "Additional tags merged last; keys here override the standard project, environment and managed_by values."
  type        = map(string)
  default     = {}
}
