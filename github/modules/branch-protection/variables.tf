variable "repository" {
  description = "Name of the repository the branch protection applies to."
  type        = string

  validation {
    condition     = can(regex("^[A-Za-z0-9._-]{1,100}$", var.repository))
    error_message = "repository must be a repository name: letters, digits, dots, underscores and hyphens."
  }
}

variable "branch" {
  description = "Branch name or pattern to protect, for example main or release/*."
  type        = string
  default     = "main"

  validation {
    condition     = length(var.branch) > 0 && length(var.branch) <= 250
    error_message = "branch must be between 1 and 250 characters."
  }
}

variable "enforce_admins" {
  description = "Apply the protection rules to repository administrators as well."
  type        = bool
  default     = true
}

variable "require_pull_request_reviews" {
  description = "Require pull request reviews before merging."
  type        = bool
  default     = true
}

variable "required_approving_review_count" {
  description = "Number of approving reviews required. One of 0 to 6."
  type        = number
  default     = 1

  validation {
    condition     = var.required_approving_review_count >= 0 && var.required_approving_review_count <= 6 && floor(var.required_approving_review_count) == var.required_approving_review_count
    error_message = "required_approving_review_count must be a whole number between 0 and 6."
  }
}

variable "dismiss_stale_reviews" {
  description = "Dismiss approvals when new commits are pushed."
  type        = bool
  default     = true
}

variable "require_code_owner_reviews" {
  description = "Require review from code owners."
  type        = bool
  default     = false
}

variable "require_status_checks" {
  description = "Require status checks to pass before merging."
  type        = bool
  default     = false
}

variable "required_status_checks" {
  description = "Status check contexts required when require_status_checks is true, for example [\"ci / validate\"]."
  type        = list(string)
  default     = []

  validation {
    condition     = alltrue([for c in var.required_status_checks : length(trimspace(c)) > 0])
    error_message = "required_status_checks must not contain empty strings."
  }
}

variable "required_linear_history" {
  description = "Require a linear commit history (no merge commits)."
  type        = bool
  default     = true
}

variable "require_conversation_resolution" {
  description = "Require all review conversations to be resolved before merging."
  type        = bool
  default     = true
}

variable "require_signed_commits" {
  description = "Require signed commits on the protected branch."
  type        = bool
  default     = false
}

variable "project" {
  description = "Short project identifier used only in the check block error message."
  type        = string
  default     = "demo"

  validation {
    condition     = can(regex("^[a-z][a-z0-9-]{1,20}$", var.project))
    error_message = "project must be 2-21 characters: lowercase letters, digits and hyphens, starting with a letter."
  }
}
