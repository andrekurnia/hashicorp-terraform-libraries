output "record_id" {
  description = "ID of the DNS record in Cloudflare."
  value       = cloudflare_record.this.id
}

output "record_name" {
  description = "Record name as stored in the zone."
  value       = cloudflare_record.this.name
}

output "record_hostname" {
  description = "Fully qualified hostname of the record."
  value       = cloudflare_record.this.hostname
}

output "record_proxied" {
  description = "Whether the record is proxied through Cloudflare."
  value       = cloudflare_record.this.proxied
}
