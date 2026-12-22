output "tunnel_id" {
  description = "ID of the Cloudflare tunnel."
  value       = cloudflare_tunnel.this.id
}

output "tunnel_name" {
  description = "Name of the Cloudflare tunnel."
  value       = cloudflare_tunnel.this.name
}

output "tunnel_cname" {
  description = "CNAME target cloudflared hostnames point at."
  value       = local.cname_target
}

output "dns_record_ids" {
  description = "Map of ingress hostname to created DNS record ID. Empty when manage_dns is false."
  value       = { for hostname, record in cloudflare_record.this : hostname => record.id }
}
