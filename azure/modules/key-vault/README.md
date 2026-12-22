# azure/key-vault

RBAC-authorized, network-restricted key vault with purge protection, soft delete and optional Secrets User role assignments.

## What it creates

| Resource | Purpose |
|---|---|
| `azurerm_key_vault` | Vault `<name_prefix>-<environment>-kv` (max 24 chars) with RBAC authorization enabled, purge protection, soft-delete retention, public network access off by default and a firewall that denies by default while letting trusted Azure services bypass. |
| `azurerm_role_assignment` | One `Key Vault Secrets User` assignment on the vault per entry of `secret_reader_object_ids`. |

Minimum provider version: `hashicorp/azurerm ~> 4.0`. The module uses the 4.x argument name `rbac_authorization_enabled` (older providers called it `enable_rbac_authorization`).

Secrets, keys and certificates are data-plane objects and are deliberately not managed here, so their values never enter Terraform state. Create them with the CLI or your deployment pipeline after applying access:

```bash
az keyvault secret set --vault-name <key_vault_name> --name db-connection --value "<value>"
```

## Inputs

| Name | Type | Default | Description |
|---|---|---|---|
| `project` | `string` | n/a | Short project identifier applied to every tag. |
| `environment` | `string` | n/a | One of `dev`, `staging`, `prod`. |
| `name_prefix` | `string` | n/a | Prefix for the derived vault name. |
| `location` | `string` | `"eastus"` | Azure region. |
| `resource_group_name` | `string` | n/a | Resource group for the vault. |
| `tenant_id` | `string` | `null` | Entra tenant ID; defaults to the current credentials' tenant. |
| `sku_name` | `string` | `"standard"` | `standard` or `premium`. |
| `purge_protection_enabled` | `bool` | `true` | Block permanent deletion during the soft-delete window. |
| `soft_delete_retention_days` | `number` | `90` | Retention days (7-90). |
| `public_network_access_enabled` | `bool` | `false` | Allow public network access. |
| `default_action` | `string` | `"Deny"` | Firewall default action: `Deny` or `Allow`. |
| `allowed_ip_ranges` | `list(string)` | `[]` | IPv4 CIDRs allowed through the firewall. |
| `secret_reader_object_ids` | `list(string)` | `[]` | Object IDs granted `Key Vault Secrets User`. |
| `tags` | `map(string)` | `{}` | Extra tags; override standard keys. |

## Outputs

| Name | Description |
|---|---|
| `key_vault_id` | Resource ID of the vault. |
| `key_vault_name` | Globally unique vault name. |
| `key_vault_uri` | Vault URI. |

## Usage

```hcl
module "kv" {
  source = "./modules/key-vault"

  project                  = "payments"
  environment              = "prod"
  name_prefix              = "acme-payments"
  location                 = "westeurope"
  resource_group_name      = module.rg.resource_group_name
  allowed_ip_ranges        = ["203.0.113.10/32"]
  secret_reader_object_ids = [azurerm_user_assigned_identity.app.principal_id]
}
```

Access is purely role-based: grant `Key Vault Secrets Officer` to humans who manage secrets and `Key Vault Secrets User` to workloads that read them. Because `public_network_access_enabled` is false, either add the caller's address to `allowed_ip_ranges` or connect through a private endpoint before using the CLI.

## Cost and cleanup

Standard vaults cost a negligible per-operation fee; premium (HSM-backed keys) costs per key and operation. With purge protection enabled, `terraform destroy` soft-deletes the vault and the name stays reserved for the retention period, so recreating the same name right away fails. Set `purge_protection_enabled = false` before creating a throwaway vault.

## Example

Runnable example: [examples/basic](examples/basic/README.md)
