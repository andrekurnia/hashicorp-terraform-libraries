output "network_id" {
  description = "ID of the VPC network."
  value       = module.vpc_network.network_id
}

output "network_name" {
  description = "Name of the VPC network."
  value       = module.vpc_network.network_name
}

output "network_self_link" {
  description = "Self link of the VPC network."
  value       = module.vpc_network.network_self_link
}

output "subnet_self_links" {
  description = "Map of subnet key to subnetwork self link."
  value       = module.vpc_network.subnet_self_links
}

output "router_name" {
  description = "Name of the Cloud Router."
  value       = module.vpc_network.router_name
}

output "nat_name" {
  description = "Name of the Cloud NAT gateway."
  value       = module.vpc_network.nat_name
}
