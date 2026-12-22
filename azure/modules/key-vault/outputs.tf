output "key_vault_id" {
  description = "Resource ID of the key vault."
  value       = azurerm_key_vault.this.id
}

output "key_vault_name" {
  description = "Globally unique name of the key vault."
  value       = azurerm_key_vault.this.name
}

output "key_vault_uri" {
  description = "Vault URI used by SDKs and the CLI."
  value       = azurerm_key_vault.this.vault_uri
}
