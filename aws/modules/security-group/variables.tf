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
  description = "Short lowercase prefix used to derive the security group name: <name_prefix>-<environment>-<sg_suffix>."
  type        = string

  validation {
    condition     = can(regex("^[a-z][a-z0-9-]{1,22}$", var.name_prefix))
    error_message = "name_prefix must be 2-23 characters: lowercase letters, digits and hyphens, starting with a letter."
  }
}

variable "sg_suffix" {
  description = "Suffix distinguishing several security groups that share one name_prefix (for example web, app, db, alb)."
  type        = string
  default     = "app"

  validation {
    condition     = can(regex("^[a-z0-9][a-z0-9-]{0,20}$", var.sg_suffix))
    error_message = "sg_suffix must be 1-21 characters of lowercase letters, digits and hyphens."
  }
}

variable "description" {
  description = "Human-readable description of what the security group is for. Must not be empty."
  type        = string
  default     = "Managed by Terraform"

  validation {
    condition     = length(trimspace(var.description)) >= 3 && length(var.description) <= 255
    error_message = "description must be 3-255 characters."
  }
}

variable "vpc_id" {
  description = "ID of the VPC that owns the security group."
  type        = string

  validation {
    condition     = can(regex("^vpc-[0-9a-f]{8,17}$", var.vpc_id))
    error_message = "vpc_id must look like a VPC identifier such as vpc-0123456789abcdef0."
  }
}

variable "ingress_rules" {
  description = "Inbound allow rules keyed by a short name. Each rule targets exactly one of cidr_ipv4, cidr_ipv6 or referenced_security_group_id. Empty by default so nothing is exposed unless listed."
  type = map(object({
    description                  = optional(string, "")
    ip_protocol                  = string
    from_port                    = optional(number)
    to_port                      = optional(number)
    cidr_ipv4                    = optional(string)
    cidr_ipv6                    = optional(string)
    referenced_security_group_id = optional(string)
  }))
  default = {}

  validation {
    condition = alltrue([
      for key, rule in var.ingress_rules :
      can(regex("^[a-z][a-z0-9-]{0,40}$", key)) &&
      contains(["tcp", "udp", "icmp", "icmpv6", "-1"], rule.ip_protocol) &&
      (
        rule.ip_protocol == "-1" ?
        rule.from_port == null && rule.to_port == null :
        rule.from_port != null && rule.to_port != null && rule.from_port >= 1 && rule.to_port <= 65535 && rule.from_port <= rule.to_port
      ) &&
      length([for target in [rule.cidr_ipv4, rule.cidr_ipv6, rule.referenced_security_group_id] : target if target != null]) == 1 &&
      (rule.cidr_ipv4 == null || can(cidrhost(rule.cidr_ipv4, 0))) &&
      (rule.cidr_ipv6 == null || can(cidrhost(rule.cidr_ipv6, 0))) &&
      (rule.referenced_security_group_id == null || can(regex("^sg-[0-9a-f]{8,17}$", rule.referenced_security_group_id)))
    ])
    error_message = "Each ingress rule needs a lowercase key, protocol tcp/udp/icmp/icmpv6/-1, ports only when the protocol is not -1 (from_port <= to_port within 1-65535), and exactly one valid target: cidr_ipv4, cidr_ipv6 or referenced_security_group_id."
  }
}

variable "egress_rules" {
  description = "Outbound allow rules keyed by a short name, same shape as ingress_rules. Defaults to allow-all IPv4 egress because AWS denies all egress when no rule exists; narrow it per workload in production."
  type = map(object({
    description                  = optional(string, "")
    ip_protocol                  = string
    from_port                    = optional(number)
    to_port                      = optional(number)
    cidr_ipv4                    = optional(string)
    cidr_ipv6                    = optional(string)
    referenced_security_group_id = optional(string)
  }))
  default = {
    allow-all-ipv4 = {
      description = "Default allow-all egress; replace with narrow rules in production"
      ip_protocol = "-1"
      cidr_ipv4   = "0.0.0.0/0"
    }
  }

  validation {
    condition = alltrue([
      for key, rule in var.egress_rules :
      can(regex("^[a-z][a-z0-9-]{0,40}$", key)) &&
      contains(["tcp", "udp", "icmp", "icmpv6", "-1"], rule.ip_protocol) &&
      (
        rule.ip_protocol == "-1" ?
        rule.from_port == null && rule.to_port == null :
        rule.from_port != null && rule.to_port != null && rule.from_port >= 1 && rule.to_port <= 65535 && rule.from_port <= rule.to_port
      ) &&
      length([for target in [rule.cidr_ipv4, rule.cidr_ipv6, rule.referenced_security_group_id] : target if target != null]) == 1 &&
      (rule.cidr_ipv4 == null || can(cidrhost(rule.cidr_ipv4, 0))) &&
      (rule.cidr_ipv6 == null || can(cidrhost(rule.cidr_ipv6, 0))) &&
      (rule.referenced_security_group_id == null || can(regex("^sg-[0-9a-f]{8,17}$", rule.referenced_security_group_id)))
    ])
    error_message = "Each egress rule needs a lowercase key, protocol tcp/udp/icmp/icmpv6/-1, ports only when the protocol is not -1 (from_port <= to_port within 1-65535), and exactly one valid target: cidr_ipv4, cidr_ipv6 or referenced_security_group_id."
  }
}

variable "tags" {
  description = "Additional tags merged last; keys here override the standard project, environment and managed_by values."
  type        = map(string)
  default     = {}
}
