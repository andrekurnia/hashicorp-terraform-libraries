output "resource_group_name" {
  description = "Resource group that holds the stack."
  value       = module.resource_group.resource_group_name
}

output "vnet_id" {
  description = "Resource ID of the virtual network."
  value       = module.virtual_network.vnet_id
}

output "subnet_id" {
  description = "Resource ID of the app subnet."
  value       = module.virtual_network.subnet_ids["app"]
}

output "vm_id" {
  description = "Resource ID of the virtual machine."
  value       = module.linux_vm.vm_id
}

output "vm_name" {
  description = "Name of the virtual machine."
  value       = module.linux_vm.vm_name
}

output "vm_private_ip" {
  description = "Private IP address of the VM."
  value       = module.linux_vm.private_ip_address
}

output "vm_public_ip" {
  description = "Public IP address of the VM, or null when it stays private."
  value       = module.linux_vm.public_ip_address
}
