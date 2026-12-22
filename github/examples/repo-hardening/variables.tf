variable "github_owner" {
  description = "GitHub user or organisation that owns the repository and team."
  type        = string
  default     = "example-org"

  validation {
    condition     = can(regex("^[A-Za-z0-9-]{1,39}$", var.github_owner))
    error_message = "github_owner must be a valid GitHub user or organisation login."
  }
}

variable "project" {
  description = "Short project identifier recorded in topics and names."
  type        = string
  default     = "demo"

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
  description = "Short prefix used to derive repository and team names."
  type        = string
  default     = "acme-demo"

  validation {
    condition     = can(regex("^[a-z][a-z0-9-]{1,22}$", var.name_prefix))
    error_message = "name_prefix must be 2-23 characters: lowercase letters, digits and hyphens, starting with a letter."
  }
}

variable "member_username" {
  description = "GitHub username of one existing organisation member added to the developers team."
  type        = string
  default     = "octocat"

  validation {
    condition     = can(regex("^[A-Za-z0-9-]{1,39}$", var.member_username))
    error_message = "member_username must be a valid GitHub username."
  }
}
