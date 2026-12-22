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
  description = "Short project identifier recorded in topics."
  type        = string
  default     = "demo"
}

variable "environment" {
  description = "Deployment environment. One of dev, staging or prod."
  type        = string
  default     = "dev"
}

variable "name_prefix" {
  description = "Short prefix used to derive the repository name."
  type        = string
  default     = "acme-demo"
}
