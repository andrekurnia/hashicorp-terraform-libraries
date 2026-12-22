variable "project" {
  description = "Short project identifier used in documentation and downstream labels."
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
  description = "Short prefix used to derive the local image name."
  type        = string

  validation {
    condition     = can(regex("^[a-z][a-z0-9-]{1,22}$", var.name_prefix))
    error_message = "name_prefix must be 2-23 characters: lowercase letters, digits and hyphens, starting with a letter."
  }
}

variable "image_suffix" {
  description = "Suffix appended to the derived image repository name."
  type        = string
  default     = "app"

  validation {
    condition     = can(regex("^[a-z][a-z0-9-]{0,20}[a-z0-9]$", var.image_suffix))
    error_message = "image_suffix must be 2-22 characters: lowercase letters, digits and hyphens."
  }
}

variable "image_tag" {
  description = "Tag applied to the built image. Never use latest for images you deploy."
  type        = string
  default     = "local"

  validation {
    condition     = can(regex("^[A-Za-z0-9_][A-Za-z0-9_.-]{0,127}$", var.image_tag))
    error_message = "image_tag must be a valid Docker tag: letters, digits, underscores, dots and hyphens."
  }
}

variable "build_context" {
  description = "Path to the Docker build context directory relative to the root module (use $${path.module}/...)."
  type        = string

  validation {
    condition     = length(trimspace(var.build_context)) > 0
    error_message = "build_context must not be empty."
  }
}

variable "dockerfile" {
  description = "Dockerfile path relative to the build context."
  type        = string
  default     = "Dockerfile"

  validation {
    condition     = length(trimspace(var.dockerfile)) > 0
    error_message = "dockerfile must not be empty."
  }
}

variable "build_args" {
  description = "Build arguments passed to the Dockerfile. Never pass secrets as build arguments; they persist in image history."
  type        = map(string)
  default     = {}
}
