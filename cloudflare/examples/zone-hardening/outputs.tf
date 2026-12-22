output "ssl_mode" {
  description = "SSL mode applied to the zone."
  value       = module.zone_tls.ssl_mode
}

output "min_tls_version" {
  description = "Minimum TLS version applied to the zone."
  value       = module.zone_tls.min_tls_version
}

output "record_hostname" {
  description = "Fully qualified hostname of the application record."
  value       = module.dns_record.record_hostname
}

output "record_proxied" {
  description = "Whether the record is proxied through Cloudflare."
  value       = module.dns_record.record_proxied
}

output "ruleset_name" {
  description = "Name of the custom WAF ruleset."
  value       = module.waf_ruleset.ruleset_name
}

output "rule_count" {
  description = "Number of custom rules deployed."
  value       = module.waf_ruleset.rule_count
}
