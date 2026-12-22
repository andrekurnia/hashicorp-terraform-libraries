locals {
  name = trim(substr("${var.name_prefix}-${var.environment}-kv", 0, 24), "-")

  tags = merge(
    {
      project     = var.project
      environment = var.environment
      managed_by  = "terraform"
    },
    var.tags,
  )
}

data "azurerm_client_config" "current" {}

resource "azurerm_key_vault" "this" {
  name                          = local.name
  location                      = var.location
  resource_group_name           = var.resource_group_name
  tenant_id                     = coalesce(var.tenant_id, data.azurerm_client_config.current.tenant_id)
  sku_name                      = var.sku_name
  rbac_authorization_enabled    = true
  purge_protection_enabled      = var.purge_protection_enabled
  soft_delete_retention_days    = var.soft_delete_retention_days
  public_network_access_enabled = var.public_network_access_enabled
  tags                          = merge(local.tags, { Name = local.name })

  network_acls {
    default_action             = var.default_action
    bypass                     = "AzureServices"
    ip_rules                   = var.allowed_ip_ranges
    virtual_network_subnet_ids = []
  }
}

resource "azurerm_role_assignment" "secret_reader" {
  for_each = toset(var.secret_reader_object_ids)

  scope                = azurerm_key_vault.this.id
  role_definition_name = "Key Vault Secrets User"
  principal_id         = each.value
}

check "key_vault_name_length" {
  assert {
    condition     = length(local.name) >= 3 && length(local.name) <= 24
    error_message = "The derived key vault name must be 3-24 characters; shorten name_prefix."
  }
}
