variable "project" {
  description = "GCP project ID that owns the Cloud SQL instance."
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
  description = "Short lowercase prefix used to derive the instance name: <name_prefix>-<environment>-<db_suffix>."
  type        = string

  validation {
    condition     = can(regex("^[a-z][a-z0-9-]{1,20}$", var.name_prefix))
    error_message = "name_prefix must be 2-21 characters: lowercase letters, digits and hyphens, starting with a letter."
  }
}

variable "db_suffix" {
  description = "Suffix distinguishing several Cloud SQL instances sharing one name_prefix."
  type        = string
  default     = "pg"

  validation {
    condition     = can(regex("^[a-z][a-z0-9-]{0,18}$", var.db_suffix))
    error_message = "db_suffix must be 1-19 characters: lowercase letters, digits and hyphens, starting with a letter."
  }
}

variable "region" {
  description = "Region for the instance and the private IP range."
  type        = string
  default     = "us-central1"

  validation {
    condition     = can(regex("^[a-z]+-[a-z]+[0-9]+$", var.region))
    error_message = "region must look like us-central1 or europe-west1."
  }
}

variable "database_version" {
  description = "Cloud SQL database engine and version, for example POSTGRES_16."
  type        = string
  default     = "POSTGRES_16"

  validation {
    condition     = can(regex("^POSTGRES_[0-9]{1,2}$", var.database_version))
    error_message = "database_version must be a PostgreSQL version such as POSTGRES_16."
  }
}

variable "tier" {
  description = "Machine tier for the instance."
  type        = string
  default     = "db-f1-micro"

  validation {
    condition     = can(regex("^db-[a-z0-9-]+$", var.tier))
    error_message = "tier must look like db-f1-micro or db-custom-1-3840."
  }
}

variable "disk_size_gb" {
  description = "Initial SSD storage size in GiB; autoscaling can grow it."
  type        = number
  default     = 20

  validation {
    condition     = var.disk_size_gb >= 10 && var.disk_size_gb <= 65536
    error_message = "disk_size_gb must be between 10 and 65536."
  }
}

variable "multi_az" {
  description = "Run a regional (high-availability) instance with a standby. Recommended for production."
  type        = bool
  default     = false
}

variable "backup_retention_days" {
  description = "Number of automated backups retained (1-365). Point-in-time recovery is always enabled."
  type        = number
  default     = 7

  validation {
    condition     = var.backup_retention_days >= 1 && var.backup_retention_days <= 365
    error_message = "backup_retention_days must be between 1 and 365."
  }
}

variable "deletion_protection" {
  description = "Block accidental deletion of the instance. Set to false and apply before terraform destroy."
  type        = bool
  default     = true
}

variable "db_name" {
  description = "Application database created inside the instance."
  type        = string
  default     = "app"

  validation {
    condition     = can(regex("^[a-z][a-z0-9_]{0,62}$", var.db_name))
    error_message = "db_name must start with a lowercase letter and contain only lowercase letters, digits and underscores."
  }
}

variable "network" {
  description = "Self link (or name) of the VPC network that hosts the private IP range. The instance has no public IP."
  type        = string
}

variable "private_ip_prefix_length" {
  description = "Prefix length of the internal range reserved for private service access (16-24)."
  type        = number
  default     = 16

  validation {
    condition     = var.private_ip_prefix_length >= 16 && var.private_ip_prefix_length <= 24
    error_message = "private_ip_prefix_length must be between 16 and 24."
  }
}

variable "labels" {
  description = "Additional labels merged last; keys here override the standard project, environment and managed_by values."
  type        = map(string)
  default     = {}
}
