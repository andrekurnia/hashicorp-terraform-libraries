output "resource_group_name" {
  description = "Name of the resource group."
  value       = module.resource_group.resource_group_name
}

output "resource_group_id" {
  description = "Resource ID of the resource group."
  value       = module.resource_group.resource_group_id
}

output "location" {
  description = "Azure region the resource group lives in."
  value       = module.resource_group.location
}
