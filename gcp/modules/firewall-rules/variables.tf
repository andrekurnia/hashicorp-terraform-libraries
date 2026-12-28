variable "project" {
  description = "GCP project ID that owns the firewall rules."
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
  description = "Short lowercase prefix used to derive firewall rule names: <name_prefix>-<environment>-<rule key>."
  type        = string

  validation {
    condition     = can(regex("^[a-z][a-z0-9-]{1,20}$", var.name_prefix))
    error_message = "name_prefix must be 2-21 characters: lowercase letters, digits and hyphens, starting with a letter."
  }
}

variable "network" {
  description = "Name or self link of the VPC network the rules attach to."
  type        = string

  validation {
    condition     = can(regex("^([a-z][a-z0-9-]{0,61}[a-z0-9]|projects/[a-z][a-z0-9-]{4,28}[a-z0-9]/global/networks/[a-z][a-z0-9-]{0,61}[a-z0-9])$", var.network))
    error_message = "network must be a VPC network name or a projects/<project>/global/networks/<name> self link."
  }
}

variable "rules" {
  description = "Firewall rules keyed by a short name (for example web, internal, deny-egress). Each rule must define exactly one of allow or deny, valid CIDR ranges, and sources for INGRESS or destinations for EGRESS."
  type = map(object({
    direction          = optional(string, "INGRESS")
    priority           = optional(number, 1000)
    description        = optional(string, "Managed by Terraform")
    source_ranges      = optional(list(string), [])
    destination_ranges = optional(list(string), [])
    source_tags        = optional(list(string), [])
    target_tags        = optional(list(string), [])
    allow = optional(list(object({
      protocol = string
      ports    = optional(list(string), [])
    })), [])
    deny = optional(list(object({
      protocol = string
      ports    = optional(list(string), [])
    })), [])
    disabled = optional(bool, false)
  }))
  default = {}

  validation {
    condition = alltrue([
      for key, rule in var.rules :
      can(regex("^[a-z][a-z0-9-]{0,30}$", key)) &&
      contains(["INGRESS", "EGRESS"], rule.direction) &&
      rule.priority >= 0 && rule.priority <= 65535 &&
      ((length(rule.allow) > 0) != (length(rule.deny) > 0)) &&
      (rule.direction == "INGRESS" ? length(rule.source_ranges) + length(rule.source_tags) > 0 : length(rule.destination_ranges) > 0) &&
      alltrue([for cidr in concat(rule.source_ranges, rule.destination_ranges) : can(cidrhost(cidr, 0))]) &&
      alltrue([
        for entry in concat(rule.allow, rule.deny) :
        can(regex("^([a-z]+|[0-9]{1,3})$", entry.protocol)) &&
        alltrue([for port in entry.ports : can(regex("^[0-9]{1,5}(-[0-9]{1,5})?$", port))])
      ])
    ])
    error_message = "Each rule needs a lowercase key, direction INGRESS or EGRESS, priority 0-65535, exactly one of allow or deny (protocol such as tcp/udp/icmp/all and optional port or port-range strings), valid CIDRs, and sources for INGRESS or destinations for EGRESS."
  }
}

variable "allow_iap_ssh" {
  description = "Create an ingress rule allowing TCP 22 only from the Identity-Aware Proxy range 35.235.240.0/20, so SSH works without public IPs."
  type        = bool
  default     = true
}

variable "labels" {
  description = "Additional labels merged last; keys here override the standard project, environment and managed_by values."
  type        = map(string)
  default     = {}
}
