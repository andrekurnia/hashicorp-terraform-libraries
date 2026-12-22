variable "github_owner" {
  description = "GitHub user or organisation that owns the repository."
  type        = string
  default     = "example-org"

  validation {
    condition     = can(regex("^[A-Za-z0-9-]{1,39}$", var.github_owner))
    error_message = "github_owner must be a valid GitHub user or organisation login."
  }
}

variable "project" {
  description = "Short project identifier used in the check message."
  type        = string
  default     = "demo"
}

variable "repository" {
  description = "Name of an existing repository to protect."
  type        = string
  default     = "acme-demo-dev"
}
