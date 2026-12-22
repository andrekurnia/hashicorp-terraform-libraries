variable "project" {
  description = "Short project identifier recorded in repository topics."
  type        = string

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
  description = "Short prefix used to derive the repository name when repo_name is null."
  type        = string

  validation {
    condition     = can(regex("^[a-z][a-z0-9-]{1,22}$", var.name_prefix))
    error_message = "name_prefix must be 2-23 characters: lowercase letters, digits and hyphens, starting with a letter."
  }
}

variable "repo_name" {
  description = "Repository name. Null derives <name_prefix>-<environment>."
  type        = string
  default     = null

  validation {
    condition     = var.repo_name == null || can(regex("^[A-Za-z0-9._-]{1,100}$", var.repo_name))
    error_message = "repo_name must be 1-100 characters: letters, digits, dots, underscores and hyphens."
  }
}

variable "description" {
  description = "Repository description."
  type        = string
  default     = "Managed by Terraform"

  validation {
    condition     = length(var.description) <= 350
    error_message = "description must be at most 350 characters."
  }
}

variable "visibility" {
  description = "Repository visibility. One of private or internal; public is deliberately not allowed."
  type        = string
  default     = "private"

  validation {
    condition     = contains(["private", "internal"], var.visibility)
    error_message = "visibility must be one of: private, internal."
  }
}

variable "has_issues" {
  description = "Enable the repository issue tracker."
  type        = bool
  default     = true
}

variable "topics" {
  description = "Extra topics added to the standard project, environment and managed-by topics."
  type        = list(string)
  default     = []

  validation {
    condition     = alltrue([for t in var.topics : can(regex("^[a-z0-9][a-z0-9-]{0,49}$", t))])
    error_message = "Each topic must be lowercase letters, digits and hyphens, at most 50 characters."
  }
}

variable "vulnerability_alerts" {
  description = "Enable Dependabot vulnerability alerts on the repository."
  type        = bool
  default     = true
}

variable "gitignore_template" {
  description = "Optional GitHub .gitignore template name used when auto_init is true, for example Terraform."
  type        = string
  default     = null
}
