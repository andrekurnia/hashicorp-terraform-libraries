output "settings_id" {
  description = "ID of the zone settings override resource."
  value       = module.zone_tls.settings_id
}

output "ssl_mode" {
  description = "SSL mode applied to the zone."
  value       = module.zone_tls.ssl_mode
}

output "min_tls_version" {
  description = "Minimum TLS version applied to the zone."
  value       = module.zone_tls.min_tls_version
}
