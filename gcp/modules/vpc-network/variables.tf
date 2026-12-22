variable "project" {
  description = "GCP project ID that owns the network resources."
  type        = string

  validation {
    condition     = can(regex("^[a-z][a-z0-9-]{4,28}[a-z0-9]$", var.project))
    error_message = "project must be a GCP project ID: 6-30 lowercase letters, digits or hyphens, starting with a letter and not ending with a hyphen."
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
  description = "Short lowercase prefix used to derive VPC, subnet, router and NAT names: <name_prefix>-<environment>-<suffix>."
  type        = string

  validation {
    condition     = can(regex("^[a-z][a-z0-9-]{1,20}$", var.name_prefix))
    error_message = "name_prefix must be 2-21 characters: lowercase letters, digits and hyphens, starting with a letter."
  }
}

variable "region" {
  description = "Default region for subnets without an explicit region, the Cloud Router and the NAT gateway."
  type        = string
  default     = "us-central1"

  validation {
    condition     = can(regex("^[a-z]+-[a-z]+[0-9]+$", var.region))
    error_message = "region must look like us-central1 or europe-west1."
  }
}

variable "routing_mode" {
  description = "Dynamic routing mode: REGIONAL (default, least privilege) or GLOBAL."
  type        = string
  default     = "REGIONAL"

  validation {
    condition     = contains(["REGIONAL", "GLOBAL"], var.routing_mode)
    error_message = "routing_mode must be REGIONAL or GLOBAL."
  }
}

variable "subnets" {
  description = "Subnets keyed by short name. Each subnet gets private Google access and VPC flow logs by default."
  type = map(object({
    cidr_range               = string
    region                   = optional(string)
    private_ip_google_access = optional(bool, true)
    enable_flow_logs         = optional(bool, true)
  }))

  validation {
    condition     = length(var.subnets) > 0 && alltrue([for s in values(var.subnets) : can(cidrhost(s.cidr_range, 0))])
    error_message = "subnets must contain at least one subnet and every cidr_range must be a valid CIDR block."
  }

  validation {
    condition     = alltrue([for k in keys(var.subnets) : can(regex("^[a-z][a-z0-9-]{0,18}$", k))])
    error_message = "Subnet keys must be 1-19 characters: lowercase letters, digits and hyphens, starting with a letter."
  }
}

variable "allow_iap_ssh" {
  description = "Create an ingress rule allowing TCP 22 only from the Identity-Aware Proxy range 35.235.240.0/20, so SSH works without public IPs."
  type        = bool
  default     = true
}

variable "allow_internal" {
  description = "Create an ingress rule allowing traffic between the VPC's own subnet ranges (TCP and ICMP)."
  type        = bool
  default     = true
}

variable "labels" {
  description = "Additional labels merged last; keys here override the standard project, environment and managed_by values."
  type        = map(string)
  default     = {}
}
