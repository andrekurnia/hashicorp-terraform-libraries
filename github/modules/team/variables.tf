variable "project" {
  description = "Short project identifier used to derive the team name."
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
  description = "Short prefix used to derive the team name."
  type        = string

  validation {
    condition     = can(regex("^[a-z][a-z0-9-]{1,22}$", var.name_prefix))
    error_message = "name_prefix must be 2-23 characters: lowercase letters, digits and hyphens, starting with a letter."
  }
}

variable "team_suffix" {
  description = "Suffix appended to the team name: <name_prefix>-<environment>-<team_suffix>."
  type        = string
  default     = "developers"

  validation {
    condition     = can(regex("^[a-z][a-z0-9-]{0,20}[a-z0-9]$", var.team_suffix))
    error_message = "team_suffix must be lowercase letters, digits and hyphens and end with a letter or digit."
  }
}

variable "description" {
  description = "Team description."
  type        = string
  default     = "Managed by Terraform"
}

variable "privacy" {
  description = "Team visibility. One of closed or secret."
  type        = string
  default     = "closed"

  validation {
    condition     = contains(["closed", "secret"], var.privacy)
    error_message = "privacy must be one of: closed, secret."
  }
}

variable "members" {
  description = "Map of GitHub username to team role (member or maintainer)."
  type        = map(string)
  default     = {}

  validation {
    condition     = length(var.members) <= 100
    error_message = "members must contain at most 100 entries."
  }

  validation {
    condition     = alltrue([for role in values(var.members) : contains(["member", "maintainer"], role)])
    error_message = "Each member role must be one of: member, maintainer."
  }
}

variable "repositories" {
  description = "Map of repository name to team permission (pull, triage, push or maintain). Admin is deliberately not allowed."
  type        = map(string)
  default     = {}

  validation {
    condition     = alltrue([for permission in values(var.repositories) : contains(["pull", "triage", "push", "maintain"], permission)])
    error_message = "Each repository permission must be one of: pull, triage, push, maintain."
  }
}
