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
  description = "Short lowercase prefix used to derive policy names: <name_prefix>-<environment>-<policy>."
  type        = string

  validation {
    condition     = can(regex("^[a-z][a-z0-9-]{1,22}$", var.name_prefix))
    error_message = "name_prefix must be 2-23 characters: lowercase letters, digits and hyphens, starting with a letter."
  }
}

variable "namespace" {
  description = "Namespace the policies are created in. Policies only affect pods selected in this namespace."
  type        = string

  validation {
    condition     = can(regex("^[a-z][a-z0-9-]{0,61}[a-z0-9]$", var.namespace))
    error_message = "namespace must be a lowercase DNS label of at most 63 characters."
  }
}

variable "default_deny_ingress" {
  description = "Create a NetworkPolicy that denies all ingress to every pod in the namespace. Keep true and open only what allow_ingress_rules lists."
  type        = bool
  default     = true
}

variable "default_deny_egress" {
  description = "Create a NetworkPolicy that denies all egress from every pod in the namespace. Off by default because most clusters need DNS and external APIs; turn on with allow_dns_egress for zero-trust egress."
  type        = bool
  default     = false
}

variable "allow_dns_egress" {
  description = "When default_deny_egress is true, add a policy allowing UDP and TCP port 53 to the cluster DNS namespace."
  type        = bool
  default     = true
}

variable "dns_namespace" {
  description = "Namespace that runs cluster DNS (usually kube-system). Matched through the kubernetes.io/metadata.name label."
  type        = string
  default     = "kube-system"

  validation {
    condition     = can(regex("^[a-z][a-z0-9-]{0,61}[a-z0-9]$", var.dns_namespace))
    error_message = "dns_namespace must be a lowercase DNS label of at most 63 characters."
  }
}

variable "allow_ingress_rules" {
  description = "Additional ingress allow policies keyed by a short name (for example web, monitoring). Each policy admits the listed ports from the listed namespaces and/or CIDR. An empty ports list admits every port from those sources."
  type = map(object({
    ports = optional(list(object({
      protocol = string
      port     = optional(string)
    })), [])
    from_namespaces = optional(list(string), [])
    cidr            = optional(string)
  }))
  default = {}

  validation {
    condition = alltrue([
      for key, rule in var.allow_ingress_rules :
      can(regex("^[a-z][a-z0-9-]{0,20}$", key)) &&
      length(rule.from_namespaces) + (rule.cidr == null ? 0 : 1) >= 1 &&
      alltrue([for ns in rule.from_namespaces : can(regex("^[a-z][a-z0-9-]{0,61}[a-z0-9]$", ns))]) &&
      (rule.cidr == null || can(cidrhost(rule.cidr, 0))) &&
      alltrue([
        for port in rule.ports :
        contains(["TCP", "UDP", "SCTP"], port.protocol) &&
        (port.port == null || try(tonumber(port.port) >= 1 && tonumber(port.port) <= 65535, false))
      ])
    ])
    error_message = "Each allow_ingress_rules entry needs a lowercase key, at least one source (from_namespaces and/or a valid cidr), valid namespace names, and ports with protocol TCP/UDP/SCTP and an optional numeric port between 1 and 65535."
  }
}

variable "labels" {
  description = "Extra labels merged last; keys here override the standard values."
  type        = map(string)
  default     = {}
}
