output "ruleset_id" {
  description = "ID of the custom firewall ruleset."
  value       = cloudflare_ruleset.this.id
}

output "ruleset_name" {
  description = "Name of the custom firewall ruleset."
  value       = cloudflare_ruleset.this.name
}

output "rule_count" {
  description = "Number of rules in the ruleset."
  value       = length(var.rules)
}
