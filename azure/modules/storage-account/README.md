# azure/storage-account

Private, TLS-only storage account with blob versioning, soft delete, shared-key access disabled and optional private containers.

## What it creates

| Resource | Purpose |
|---|---|
| `azurerm_storage_account` | Account with a derived lowercase alphanumeric name, HTTPS-only traffic, minimum TLS 1.2, no nested public access, no cross-tenant replication, optional public network access and shared-key access (both off by default), blob versioning and delete retention. |
| `azurerm_storage_container` | One private container per entry of `containers`. |

Minimum provider version: `hashicorp/azurerm ~> 4.0`. With `shared_access_key_enabled = false` (default) clients must authenticate with Microsoft Entra ID (for example `az storage container list --auth-mode login` or a managed identity with the Storage Blob Data Contributor role). With `public_network_access_enabled = false` (default) you need a private endpoint or a service-endpoint firewall rule to reach the data plane.

## Inputs

| Name | Type | Default | Description |
|---|---|---|---|
| `project` | `string` | n/a | Short project identifier applied to every tag. |
| `environment` | `string` | n/a | One of `dev`, `staging`, `prod`. |
| `name_prefix` | `string` | n/a | Prefix for the derived globally unique account name. |
| `storage_suffix` | `string` | `"sa"` | Lowercase alphanumeric suffix. |
| `location` | `string` | `"eastus"` | Azure region. |
| `resource_group_name` | `string` | n/a | Resource group for all resources. |
| `account_tier` | `string` | `"Standard"` | `Standard` or `Premium`. |
| `account_replication_type` | `string` | `"LRS"` | Replication strategy. |
| `blob_versioning_enabled` | `bool` | `true` | Enable blob versioning. |
| `blob_delete_retention_days` | `number` | `7` | Soft-delete retention days. |
| `public_network_access_enabled` | `bool` | `false` | Allow public network access. |
| `shared_access_key_enabled` | `bool` | `false` | Allow account-key authorization. |
| `containers` | `map(object)` | `{}` | Containers to create; `access_type` must be `private`. |
| `tags` | `map(string)` | `{}` | Extra tags; override standard keys. |

## Outputs

| Name | Description |
|---|---|
| `storage_account_id` | Resource ID of the account. |
| `storage_account_name` | Globally unique account name. |
| `primary_blob_endpoint` | Blob endpoint URL. |
| `container_ids` | Map of container name to resource ID. |

## Usage

```hcl
module "storage" {
  source = "./modules/storage-account"

  project             = "payments"
  environment         = "prod"
  name_prefix         = "acme-payments"
  location            = "westeurope"
  resource_group_name = module.rg.resource_group_name

  containers = {
    invoices = {}
    archive  = {}
  }
}
```

The account name is `<name_prefix><environment><storage_suffix>` with hyphens removed (for example `acmepaymentsprodsa`), truncated to 24 characters. Because it is globally unique, keep an organisation hint in `name_prefix`.

## Cost and cleanup

Billed for stored data, transactions and replication (LRS is cheapest; GRS and GZRS roughly double storage). Enable soft delete and versioning knowingly: both retain deleted data and its storage charges. A storage account with containers or blobs fails to delete until they are removed; empty the containers first, then run `terraform destroy`.

## Example

Runnable example: [examples/basic](examples/basic/README.md)
