output "deny_ingress_policy_name" {
  description = "Name of the default-deny ingress policy, or null when it was disabled."
  value       = try(kubernetes_network_policy_v1.deny_ingress[0].metadata[0].name, null)
}

output "deny_egress_policy_name" {
  description = "Name of the default-deny egress policy, or null when it was disabled."
  value       = try(kubernetes_network_policy_v1.deny_egress[0].metadata[0].name, null)
}

output "dns_egress_policy_name" {
  description = "Name of the DNS egress allow policy, or null when egress is not denied or DNS allowance is off."
  value       = try(kubernetes_network_policy_v1.allow_dns_egress[0].metadata[0].name, null)
}

output "allow_ingress_policy_names" {
  description = "Map of allow_ingress_rules key to the created policy name."
  value       = { for key, policy in kubernetes_network_policy_v1.allow_ingress : key => policy.metadata[0].name }
}

output "policy_names" {
  description = "All policy names created by this module, in a stable order."
  value = compact([
    try(kubernetes_network_policy_v1.deny_ingress[0].metadata[0].name, null),
    try(kubernetes_network_policy_v1.deny_egress[0].metadata[0].name, null),
    try(kubernetes_network_policy_v1.allow_dns_egress[0].metadata[0].name, null),
  ])
}
