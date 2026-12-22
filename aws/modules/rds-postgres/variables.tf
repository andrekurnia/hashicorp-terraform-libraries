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
  description = "Short lowercase prefix used to derive the instance identifier: <name_prefix>-<environment>-<db_suffix>."
  type        = string

  validation {
    condition     = can(regex("^[a-z][a-z0-9-]{1,22}$", var.name_prefix))
    error_message = "name_prefix must be 2-23 characters: lowercase letters, digits and hyphens, starting with a letter."
  }
}

variable "db_suffix" {
  description = "Suffix distinguishing several databases sharing one name_prefix (for example app, analytics)."
  type        = string
  default     = "app"

  validation {
    condition     = can(regex("^[a-z0-9][a-z0-9-]{0,20}$", var.db_suffix))
    error_message = "db_suffix must be 1-21 characters of lowercase letters, digits and hyphens."
  }
}

variable "engine_version" {
  description = "PostgreSQL major or full version understood by RDS (for example 16 or 16.4)."
  type        = string
  default     = "16"

  validation {
    condition     = can(regex("^[0-9]{1,2}(\\.[0-9]{1,2})?$", var.engine_version))
    error_message = "engine_version must look like 16 or 16.4."
  }
}

variable "instance_class" {
  description = "RDS instance class."
  type        = string
  default     = "db.t3.micro"

  validation {
    condition     = can(regex("^db\\.[a-z0-9]+\\.[a-z0-9]+$", var.instance_class))
    error_message = "instance_class must look like db.t3.micro."
  }
}

variable "allocated_storage" {
  description = "Initial storage in GiB."
  type        = number
  default     = 20

  validation {
    condition     = var.allocated_storage >= 20
    error_message = "allocated_storage must be at least 20 GiB for gp3."
  }
}

variable "max_allocated_storage" {
  description = "Upper storage limit in GiB for storage autoscaling. Use 0 to disable autoscaling."
  type        = number
  default     = 100

  validation {
    condition     = var.max_allocated_storage == 0 || var.max_allocated_storage >= 20
    error_message = "max_allocated_storage must be 0 or at least 20 GiB."
  }
}

variable "storage_type" {
  description = "EBS storage type for the database volume."
  type        = string
  default     = "gp3"

  validation {
    condition     = contains(["gp3", "gp2", "io1", "io2"], var.storage_type)
    error_message = "storage_type must be one of: gp3, gp2, io1, io2."
  }
}

variable "kms_key_arn" {
  description = "Optional customer-managed KMS key ARN for storage encryption. When null, RDS uses the AWS managed key aws/rds."
  type        = string
  default     = null
}

variable "db_name" {
  description = "Name of the initial database created inside the instance."
  type        = string
  default     = "app"

  validation {
    condition     = can(regex("^[a-z][a-z0-9_]{0,62}$", var.db_name))
    error_message = "db_name must start with a lowercase letter and contain only lowercase letters, digits and underscores."
  }
}

variable "master_username" {
  description = "Master user name. The password is generated and stored in AWS Secrets Manager by RDS, never in Terraform state."
  type        = string
  default     = "dbadmin"

  validation {
    condition     = can(regex("^[a-z][a-z0-9_]{2,62}$", var.master_username))
    error_message = "master_username must start with a lowercase letter and be 3-63 characters of lowercase letters, digits and underscores."
  }
}

variable "port" {
  description = "Port the database listens on."
  type        = number
  default     = 5432

  validation {
    condition     = var.port >= 1150 && var.port <= 65535
    error_message = "port must be between 1150 and 65535."
  }
}

variable "multi_az" {
  description = "Deploy a standby in a second availability zone. Recommended for production."
  type        = bool
  default     = false
}

variable "backup_retention_period" {
  description = "Days to retain automated backups (0 disables them)."
  type        = number
  default     = 7

  validation {
    condition     = var.backup_retention_period >= 0 && var.backup_retention_period <= 35
    error_message = "backup_retention_period must be between 0 and 35 days."
  }
}

variable "deletion_protection" {
  description = "Block accidental deletion of the database. Disable deliberately before terraform destroy."
  type        = bool
  default     = true
}

variable "skip_final_snapshot" {
  description = "Skip the final snapshot on destroy. Keep false for real data."
  type        = bool
  default     = false
}

variable "apply_immediately" {
  description = "Apply changes immediately instead of during the maintenance window. Keep false for production."
  type        = bool
  default     = false
}

variable "subnet_ids" {
  description = "Private subnet IDs for the DB subnet group (at least two availability zones recommended)."
  type        = list(string)

  validation {
    condition     = length(var.subnet_ids) >= 1
    error_message = "subnet_ids must contain at least one subnet."
  }
}

variable "vpc_security_group_ids" {
  description = "Security group IDs that control access to the database port."
  type        = list(string)

  validation {
    condition     = length(var.vpc_security_group_ids) >= 1
    error_message = "vpc_security_group_ids must contain at least one security group."
  }
}

variable "tags" {
  description = "Additional tags merged last; keys here override the standard project, environment and managed_by values."
  type        = map(string)
  default     = {}
}
