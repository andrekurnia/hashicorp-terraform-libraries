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
  description = "Short lowercase prefix used to derive the role name: <name_prefix>-<environment>-<role_suffix>."
  type        = string

  validation {
    condition     = can(regex("^[a-z][a-z0-9-]{1,22}$", var.name_prefix))
    error_message = "name_prefix must be 2-23 characters: lowercase letters, digits and hyphens, starting with a letter."
  }
}

variable "role_suffix" {
  description = "Suffix distinguishing several GitHub OIDC roles sharing one name_prefix."
  type        = string
  default     = "deploy"

  validation {
    condition     = can(regex("^[a-z0-9][a-z0-9-]{0,20}$", var.role_suffix))
    error_message = "role_suffix must be 1-21 characters of lowercase letters, digits and hyphens."
  }
}

variable "create_oidc_provider" {
  description = "Create the GitHub Actions OIDC provider in this account. Set false when it already exists and pass oidc_provider_arn instead."
  type        = bool
  default     = true
}

variable "oidc_provider_arn" {
  description = "ARN of an existing GitHub Actions OIDC provider. Required when create_oidc_provider is false."
  type        = string
  default     = null

  validation {
    condition     = var.oidc_provider_arn == null || can(regex("^arn:aws:iam::[0-9]{12}:oidc-provider/token\\.actions\\.githubusercontent\\.com$", var.oidc_provider_arn))
    error_message = "oidc_provider_arn must be null or the ARN of the token.actions.githubusercontent.com OIDC provider."
  }
}

variable "github_repository" {
  description = "GitHub repository allowed to assume the role, in owner/name form."
  type        = string

  validation {
    condition     = can(regex("^[A-Za-z0-9_.-]+/[A-Za-z0-9_.-]+$", var.github_repository))
    error_message = "github_repository must look like owner/repository."
  }
}

variable "allowed_branches" {
  description = "Branches whose GitHub Actions runs may assume the role. Empty list disables branch-based access."
  type        = list(string)
  default     = ["main"]

  validation {
    condition     = alltrue([for b in var.allowed_branches : can(regex("^[A-Za-z0-9._/-]+$", b))])
    error_message = "allowed_branches entries may contain only letters, digits, dot, underscore, slash and hyphen."
  }
}

variable "allowed_environments" {
  description = "GitHub deployment environments whose jobs may assume the role, for example production."
  type        = list(string)
  default     = []

  validation {
    condition     = alltrue([for e in var.allowed_environments : can(regex("^[A-Za-z0-9._-]+$", e))])
    error_message = "allowed_environments entries may contain only letters, digits, dot, underscore and hyphen."
  }
}

variable "allowed_pull_request" {
  description = "Allow pull_request-triggered runs to assume the role. Usually false because PRs from forks must not deploy."
  type        = bool
  default     = false
}

variable "policy_arns" {
  description = "Managed policy ARNs attached to the role."
  type        = list(string)
  default     = []

  validation {
    condition     = alltrue([for p in var.policy_arns : can(regex("^arn:aws[a-z-]*:iam::[0-9]{12}:policy/.+$", p))])
    error_message = "Each policy_arns entry must be a valid IAM managed policy ARN (customer managed or AWS managed)."
  }
}

variable "inline_policies" {
  description = "Map of inline policy name to JSON document attached to the role."
  type        = map(string)
  default     = {}
}

variable "max_session_duration" {
  description = "Maximum session duration in seconds for assumed-role credentials (3600-43200)."
  type        = number
  default     = 3600

  validation {
    condition     = var.max_session_duration >= 3600 && var.max_session_duration <= 43200
    error_message = "max_session_duration must be between 3600 and 43200 seconds."
  }
}

variable "tags" {
  description = "Additional tags merged last; keys here override the standard project, environment and managed_by values."
  type        = map(string)
  default     = {}
}
