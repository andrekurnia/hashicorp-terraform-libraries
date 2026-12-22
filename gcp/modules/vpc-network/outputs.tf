output "network_id" {
  description = "ID of the VPC network."
  value       = google_compute_network.this.id
}

output "network_name" {
  description = "Name of the VPC network."
  value       = google_compute_network.this.name
}

output "network_self_link" {
  description = "Self link of the VPC network, suitable for private service access and firewall attachments."
  value       = google_compute_network.this.self_link
}

output "subnet_self_links" {
  description = "Map of subnet key to subnetwork self link."
  value       = { for key, subnet in google_compute_subnetwork.this : key => subnet.self_link }
}

output "router_name" {
  description = "Name of the Cloud Router."
  value       = google_compute_router.this.name
}

output "nat_name" {
  description = "Name of the Cloud NAT gateway."
  value       = google_compute_router_nat.this.name
}
