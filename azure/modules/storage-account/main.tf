locals {
  account_name = trim(substr(lower(replace("${var.name_prefix}${var.environment}${var.storage_suffix}", "/[^a-z0-9]/", "")), 0, 24), "-")

  tags = merge(
    {
      project     = var.project
      environment = var.environment
      managed_by  = "terraform"
    },
    var.tags,
  )
}

resource "azurerm_storage_account" "this" {
  name                             = local.account_name
  resource_group_name              = var.resource_group_name
  location                         = var.location
  account_tier                     = var.account_tier
  account_replication_type         = var.account_replication_type
  https_traffic_only_enabled       = true
  min_tls_version                  = "TLS1_2"
  allow_nested_items_to_be_public  = false
  public_network_access_enabled    = var.public_network_access_enabled
  shared_access_key_enabled        = var.shared_access_key_enabled
  cross_tenant_replication_enabled = false
  tags                             = merge(local.tags, { Name = local.account_name })

  blob_properties {
    versioning_enabled = var.blob_versioning_enabled

    delete_retention_policy {
      days = var.blob_delete_retention_days
    }
  }
}

resource "azurerm_storage_container" "this" {
  for_each = var.containers

  name                  = each.key
  storage_account_id    = azurerm_storage_account.this.id
  container_access_type = each.value.access_type
}

check "account_name_length" {
  assert {
    condition     = length(local.account_name) >= 3 && length(local.account_name) <= 24
    error_message = "The derived storage account name must be 3-24 lowercase alphanumeric characters; shorten name_prefix."
  }
}
