variable "project" {
  description = "GCP project ID where the service account and its IAM bindings live."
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
  description = "Short lowercase prefix used to derive the account ID: <name_prefix>-<environment>-<account_suffix> (6-30 characters)."
  type        = string

  validation {
    condition     = can(regex("^[a-z][a-z0-9-]{1,20}$", var.name_prefix))
    error_message = "name_prefix must be 2-21 characters: lowercase letters, digits and hyphens, starting with a letter."
  }
}

variable "account_suffix" {
  description = "Suffix distinguishing several service accounts sharing one name_prefix (for example app, deploy, worker)."
  type        = string
  default     = "app"

  validation {
    condition     = can(regex("^[a-z][a-z0-9-]{0,18}$", var.account_suffix))
    error_message = "account_suffix must be 1-19 characters: lowercase letters, digits and hyphens, starting with a letter."
  }
}

variable "display_name" {
  description = "Human-friendly display name. When null, a name derived from the account ID is used."
  type        = string
  default     = null
}

variable "description" {
  description = "Description shown in the IAM console."
  type        = string
  default     = "Dedicated service account managed by Terraform"
}

variable "roles" {
  description = "Project-level IAM roles granted to the service account on var.project, for example roles/logging.logWriter. Prefer predefined roles with the narrowest permissions."
  type        = list(string)
  default     = []

  validation {
    condition     = alltrue([for r in var.roles : can(regex("^roles/[a-zA-Z0-9_.]+$", r))])
    error_message = "Each roles entry must be a predefined role starting with roles/, for example roles/logging.logWriter."
  }
}

variable "workload_identity_members" {
  description = "Principals allowed to impersonate the service account via roles/iam.workloadIdentityUser, for example serviceAccount:<project>.svc.id.goog[namespace/ksa] for GKE or principal://iam.googleapis.com/... for GitHub Actions pools."
  type        = list(string)
  default     = []

  validation {
    condition     = alltrue([for m in var.workload_identity_members : can(regex("^(serviceAccount|principal|principalSet):.+$", m))])
    error_message = "workload_identity_members entries must start with serviceAccount:, principal: or principalSet:."
  }
}
