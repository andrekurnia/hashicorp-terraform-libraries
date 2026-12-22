variable "project" {
  description = "GCP project ID that owns the instance."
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
  description = "Short lowercase prefix used to derive the instance name: <name_prefix>-<environment>-<instance_suffix>."
  type        = string

  validation {
    condition     = can(regex("^[a-z][a-z0-9-]{1,20}$", var.name_prefix))
    error_message = "name_prefix must be 2-21 characters: lowercase letters, digits and hyphens, starting with a letter."
  }
}

variable "instance_suffix" {
  description = "Suffix distinguishing several instances sharing one name_prefix (for example app, web, worker)."
  type        = string
  default     = "app"

  validation {
    condition     = can(regex("^[a-z][a-z0-9-]{0,18}$", var.instance_suffix))
    error_message = "instance_suffix must be 1-19 characters: lowercase letters, digits and hyphens, starting with a letter."
  }
}

variable "zone" {
  description = "Zone the instance runs in. Use the same region as the subnet."
  type        = string
  default     = "us-central1-a"

  validation {
    condition     = can(regex("^[a-z]+-[a-z]+[0-9]+-[a-z]$", var.zone))
    error_message = "zone must look like us-central1-a."
  }
}

variable "machine_type" {
  description = "Compute Engine machine type."
  type        = string
  default     = "e2-micro"

  validation {
    condition     = can(regex("^[a-z0-9-]+$", var.machine_type))
    error_message = "machine_type must be a machine type name such as e2-micro or n2-standard-2."
  }
}

variable "subnet" {
  description = "Subnetwork self link the instance attaches to. The instance gets a private IP only; there is no external address."
  type        = string
}

variable "service_account_email" {
  description = "Service account attached to the instance. When null, the instance runs with no custom service account."
  type        = string
  default     = null

  validation {
    condition     = var.service_account_email == null || can(regex("^[a-z0-9-]+@[a-z0-9-]+\\.iam\\.gserviceaccount\\.com$", var.service_account_email))
    error_message = "service_account_email must be null or a service account email like name@project.iam.gserviceaccount.com."
  }
}

variable "enable_os_login" {
  description = "Enable OS Login on the instance metadata so SSH access is managed through IAM instead of metadata SSH keys."
  type        = bool
  default     = true
}

variable "deletion_protection" {
  description = "Block accidental deletion of the instance. Set to false before terraform destroy."
  type        = bool
  default     = true
}

variable "image_project" {
  description = "Image project for the boot disk."
  type        = string
  default     = "debian-cloud"
}

variable "image_family" {
  description = "Image family for the boot disk."
  type        = string
  default     = "debian-12"
}

variable "boot_disk_size_gb" {
  description = "Boot disk size in GiB."
  type        = number
  default     = 20

  validation {
    condition     = var.boot_disk_size_gb >= 10 && var.boot_disk_size_gb <= 65536
    error_message = "boot_disk_size_gb must be between 10 and 65536."
  }
}

variable "boot_disk_type" {
  description = "Boot disk type."
  type        = string
  default     = "pd-balanced"

  validation {
    condition     = contains(["pd-standard", "pd-balanced", "pd-ssd"], var.boot_disk_type)
    error_message = "boot_disk_type must be one of: pd-standard, pd-balanced, pd-ssd."
  }
}

variable "labels" {
  description = "Additional labels merged last; keys here override the standard project, environment and managed_by values."
  type        = map(string)
  default     = {}
}
