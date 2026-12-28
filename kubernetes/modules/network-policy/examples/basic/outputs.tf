output "namespace_name" {
  description = "Namespace that holds the policies."
  value       = module.namespace.namespace_name
}

output "deny_ingress_policy_name" {
  description = "Name of the default-deny ingress policy."
  value       = module.network_policy.deny_ingress_policy_name
}

output "deny_egress_policy_name" {
  description = "Name of the default-deny egress policy."
  value       = module.network_policy.deny_egress_policy_name
}

output "dns_egress_policy_name" {
  description = "Name of the DNS egress allow policy."
  value       = module.network_policy.dns_egress_policy_name
}

output "allow_ingress_policy_names" {
  description = "Map of allow rule key to policy name."
  value       = module.network_policy.allow_ingress_policy_names
}

output "policy_names" {
  description = "All policy names created by the module."
  value       = module.network_policy.policy_names
}
