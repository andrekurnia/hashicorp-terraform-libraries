output "ruleset_id" {
  description = "ID of the custom firewall ruleset."
  value       = module.waf_ruleset.ruleset_id
}

output "ruleset_name" {
  description = "Name of the custom firewall ruleset."
  value       = module.waf_ruleset.ruleset_name
}

output "rule_count" {
  description = "Number of rules in the ruleset."
  value       = module.waf_ruleset.rule_count
}
