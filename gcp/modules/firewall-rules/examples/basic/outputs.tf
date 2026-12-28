output "rule_names" {
  description = "Map of rule key to firewall rule name."
  value       = module.firewall_rules.rule_names
}

output "rule_self_links" {
  description = "Map of rule key to firewall rule self link."
  value       = module.firewall_rules.rule_self_links
}

output "iap_ssh_rule_name" {
  description = "Name of the IAP SSH rule."
  value       = module.firewall_rules.iap_ssh_rule_name
}

output "firewall_names" {
  description = "All firewall rule names created by the module."
  value       = module.firewall_rules.firewall_names
}
