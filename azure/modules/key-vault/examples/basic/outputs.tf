output "resource_group_name" {
  description = "Resource group that holds the key vault."
  value       = module.resource_group.resource_group_name
}

output "key_vault_id" {
  description = "Resource ID of the key vault."
  value       = module.key_vault.key_vault_id
}

output "key_vault_name" {
  description = "Globally unique name of the key vault."
  value       = module.key_vault.key_vault_name
}

output "key_vault_uri" {
  description = "Vault URI used by SDKs and the CLI."
  value       = module.key_vault.key_vault_uri
}
