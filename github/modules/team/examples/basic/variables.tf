variable "github_owner" {
  description = "GitHub organisation that owns the team."
  type        = string
  default     = "example-org"

  validation {
    condition     = can(regex("^[A-Za-z0-9-]{1,39}$", var.github_owner))
    error_message = "github_owner must be a valid GitHub user or organisation login."
  }
}

variable "project" {
  description = "Short project identifier used to derive the team name."
  type        = string
  default     = "demo"
}

variable "environment" {
  description = "Deployment environment. One of dev, staging or prod."
  type        = string
  default     = "dev"
}

variable "name_prefix" {
  description = "Short prefix used to derive the team name."
  type        = string
  default     = "acme-demo"
}

variable "member_username" {
  description = "GitHub username of one existing organisation member to add."
  type        = string
  default     = "octocat"

  validation {
    condition     = can(regex("^[A-Za-z0-9-]{1,39}$", var.member_username))
    error_message = "member_username must be a valid GitHub username."
  }
}
