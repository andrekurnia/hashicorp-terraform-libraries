output "tunnel_id" {
  description = "ID of the Cloudflare tunnel."
  value       = module.tunnel.tunnel_id
}

output "tunnel_name" {
  description = "Name of the Cloudflare tunnel."
  value       = module.tunnel.tunnel_name
}

output "tunnel_cname" {
  description = "CNAME target cloudflared hostnames point at."
  value       = module.tunnel.tunnel_cname
}

output "dns_record_ids" {
  description = "Map of ingress hostname to DNS record ID."
  value       = module.tunnel.dns_record_ids
}
