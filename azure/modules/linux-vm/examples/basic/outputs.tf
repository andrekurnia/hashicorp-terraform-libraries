output "resource_group_name" {
  description = "Resource group that holds the VM stack."
  value       = module.resource_group.resource_group_name
}

output "subnet_id" {
  description = "Subnet the VM network interface attaches to."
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

output "private_ip_address" {
  description = "Private IP address of the VM."
  value       = module.linux_vm.private_ip_address
}

output "public_ip_address" {
  description = "Public IP address, or null when the VM stays private."
  value       = module.linux_vm.public_ip_address
}

output "network_security_group_id" {
  description = "Resource ID of the NSG attached to the VM."
  value       = module.linux_vm.network_security_group_id
}
