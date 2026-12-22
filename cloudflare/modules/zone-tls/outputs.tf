output "settings_id" {
  description = "ID of the zone settings override resource."
  value       = cloudflare_zone_settings_override.this.id
}

output "ssl_mode" {
  description = "SSL mode applied to the zone."
  value       = var.ssl_mode
}

output "min_tls_version" {
  description = "Minimum TLS version applied to the zone."
  value       = var.min_tls_version
}
