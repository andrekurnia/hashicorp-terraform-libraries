output "vnet_id" {
  description = "Resource ID of the virtual network."
  value       = azurerm_virtual_network.this.id
}

output "vnet_name" {
  description = "Name of the virtual network."
  value       = azurerm_virtual_network.this.name
}

output "address_space" {
  description = "Address spaces assigned to the virtual network."
  value       = azurerm_virtual_network.this.address_space
}

output "subnet_ids" {
  description = "Map of subnet key to subnet resource ID."
  value       = { for key, subnet in azurerm_subnet.this : key => subnet.id }
}

output "subnet_names" {
  description = "Map of subnet key to subnet name."
  value       = { for key, subnet in azurerm_subnet.this : key => subnet.name }
}

output "nsg_ids" {
  description = "Map of subnet key to the ID of the network security group associated with it."
  value       = { for key, nsg in azurerm_network_security_group.this : key => nsg.id }
}
