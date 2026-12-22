variable "project" {
  description = "Short project identifier applied to every label set."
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
  description = "Short prefix used to derive the Docker network name."
  type        = string

  validation {
    condition     = can(regex("^[a-z][a-z0-9-]{1,22}$", var.name_prefix))
    error_message = "name_prefix must be 2-23 characters: lowercase letters, digits and hyphens, starting with a letter."
  }
}

variable "network_suffix" {
  description = "Suffix appended to the derived Docker network name."
  type        = string
  default     = "app"

  validation {
    condition     = can(regex("^[a-z][a-z0-9-]{0,20}[a-z0-9]$", var.network_suffix))
    error_message = "network_suffix must be 2-22 characters: lowercase letters, digits and hyphens."
  }
}

variable "driver" {
  description = "Docker network driver. One of bridge, overlay or macvlan."
  type        = string
  default     = "bridge"

  validation {
    condition     = contains(["bridge", "overlay", "macvlan"], var.driver)
    error_message = "driver must be one of: bridge, overlay, macvlan."
  }
}

variable "internal" {
  description = "Restrict the network to containers on it, cutting off external routing. Keep false only when containers need outbound internet access."
  type        = bool
  default     = false
}

variable "labels" {
  description = "Extra Docker labels merged last; keys here override the standard values."
  type        = map(string)
  default     = {}
}
