output "rule_names" {
  description = "Map of rule key to the created firewall rule name."
  value       = { for key, rule in google_compute_firewall.this : key => rule.name }
}

output "rule_self_links" {
  description = "Map of rule key to the firewall rule self link."
  value       = { for key, rule in google_compute_firewall.this : key => rule.self_link }
}

output "iap_ssh_rule_name" {
  description = "Name of the IAP SSH rule, or null when allow_iap_ssh is false."
  value       = try(google_compute_firewall.allow_iap_ssh[0].name, null)
}

output "firewall_names" {
  description = "All firewall rule names created by this module, including the IAP SSH rule when enabled."
  value       = compact(concat([for rule in google_compute_firewall.this : rule.name], [try(google_compute_firewall.allow_iap_ssh[0].name, "")]))
}
