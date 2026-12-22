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
    condition     = can(regex("^[a-z][a-z0-9-]{1,24}$", var.name_prefix))
    error_message = "name_prefix must be 2-25 characters: lowercase letters, digits and hyphens, starting with a letter."
  }
}

variable "role_suffix" {
  description = "Suffix that distinguishes several roles sharing one name_prefix (for example app, app-ssm, ci)."
  type        = string
  default     = "app"

  validation {
    condition     = can(regex("^[a-z0-9][a-z0-9-]{0,24}$", var.role_suffix))
    error_message = "role_suffix must be 1-25 characters of lowercase letters, digits and hyphens."
  }
}

variable "role_description" {
  description = "Human readable description stored on the IAM role."
  type        = string
  default     = "IAM role managed by Terraform."
}

variable "trusted_service_principals" {
  description = "AWS service principals allowed to assume the role (for example ec2.amazonaws.com)."
  type        = list(string)

  validation {
    condition     = length(var.trusted_service_principals) > 0
    error_message = "trusted_service_principals must contain at least one service principal."
  }
}

variable "managed_policy_arns" {
  description = "AWS managed or customer managed policy ARNs attached to the role. Pass only the policies the workload needs."
  type        = list(string)
  default     = []

  validation {
    condition     = alltrue([for arn in var.managed_policy_arns : can(regex("^arn:aws[a-z-]*:iam::([0-9]{12}|aws):policy/.+$", arn))])
    error_message = "Every entry in managed_policy_arns must be an IAM policy ARN."
  }
}

variable "inline_policies" {
  description = "Map of inline policy name to JSON policy document, for permissions scoped to specific resources."
  type        = map(string)
  default     = {}
}

variable "permissions_boundary_arn" {
  description = "Optional permissions boundary ARN that caps the maximum permissions of the role."
  type        = string
  default     = null
}

variable "max_session_duration" {
  description = "Maximum session duration in seconds for the role (3600-43200)."
  type        = number
  default     = 3600

  validation {
    condition     = var.max_session_duration >= 3600 && var.max_session_duration <= 43200
    error_message = "max_session_duration must be between 3600 and 43200 seconds."
  }
}

variable "path" {
  description = "IAM path for the role. Must start and end with a slash."
  type        = string
  default     = "/"

  validation {
    condition     = can(regex("^/([A-Za-z0-9+=,.@_-]+/)*$", var.path))
    error_message = "path must start and end with '/'."
  }
}

variable "create_instance_profile" {
  description = "Also create an EC2 instance profile for this role."
  type        = bool
  default     = false
}

variable "tags" {
  description = "Additional tags merged last; keys here override the standard project, environment and managed_by values."
  type        = map(string)
  default     = {}
}
