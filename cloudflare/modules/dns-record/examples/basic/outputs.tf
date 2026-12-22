output "record_id" {
  description = "ID of the DNS record."
  value       = module.dns_record.record_id
}

output "record_name" {
  description = "Record name as stored in the zone."
  value       = module.dns_record.record_name
}

output "record_hostname" {
  description = "Fully qualified hostname of the record."
  value       = module.dns_record.record_hostname
}

output "record_proxied" {
  description = "Whether the record is proxied through Cloudflare."
  value       = module.dns_record.record_proxied
}
