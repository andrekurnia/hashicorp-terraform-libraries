output "resource_group_name" {
  description = "Resource group that holds the network."
  value       = module.resource_group.resource_group_name
}

output "vnet_id" {
  description = "Resource ID of the virtual network."
  value       = module.virtual_network.vnet_id
}

output "vnet_name" {
  description = "Name of the virtual network."
  value       = module.virtual_network.vnet_name
}

output "address_space" {
  description = "Address spaces of the virtual network."
  value       = module.virtual_network.address_space
}

output "subnet_ids" {
  description = "Map of subnet key to subnet resource ID."
  value       = module.virtual_network.subnet_ids
}

output "subnet_names" {
  description = "Map of subnet key to subnet name."
  value       = module.virtual_network.subnet_names
}

output "nsg_ids" {
  description = "Map of subnet key to NSG resource ID."
  value       = module.virtual_network.nsg_ids
}
