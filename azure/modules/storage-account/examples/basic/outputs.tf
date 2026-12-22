output "resource_group_name" {
  description = "Resource group that holds the storage account."
  value       = module.resource_group.resource_group_name
}

output "storage_account_id" {
  description = "Resource ID of the storage account."
  value       = module.storage_account.storage_account_id
}

output "storage_account_name" {
  description = "Globally unique name of the storage account."
  value       = module.storage_account.storage_account_name
}

output "primary_blob_endpoint" {
  description = "Blob endpoint URL of the storage account."
  value       = module.storage_account.primary_blob_endpoint
}

output "container_ids" {
  description = "Map of container name to container resource ID."
  value       = module.storage_account.container_ids
}
