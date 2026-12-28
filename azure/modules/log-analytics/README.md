# azure/log-analytics

Log Analytics workspace `<name_prefix>-<environment>-law` with public ingestion and query disabled, shared-key authentication disabled and a configurable retention and daily ingestion cap.

## What it creates

| Resource | Purpose |
|---|---|
| `azurerm_log_analytics_workspace` | Workspace `PerGB2018` by default, 30-day retention, `local_authentication_disabled = true`, `internet_ingestion_enabled = false`, `internet_query_enabled = false`, tagged with `project`, `environment` and `managed_by`. |

Minimum provider version: `hashicorp/azurerm ~> 4.0`. The workspace alone does not grant access: assign `Log Analytics Contributor` or `Log Analytics Reader` with Entra ID role assignments (or a private link scope) after creation. With both internet flags off, agents and queries must reach the workspace through an Azure Monitor Private Link Scope or a private endpoint.

## Inputs

| Name | Type | Default | Description |
|---|---|---|---|
| `project` | `string` | n/a | Short project identifier applied to every tag. |
| `environment` | `string` | n/a | One of `dev`, `staging`, `prod`. |
| `name_prefix` | `string` | n/a | Lowercase prefix for `<name_prefix>-<environment>-law`. |
| `location` | `string` | `"eastus"` | Azure region, for example `eastus`. |
| `resource_group_name` | `string` | n/a | Existing resource group that holds the workspace. |
| `sku` | `string` | `"PerGB2018"` | `PerGB2018`, `CapacityReservation` or `Standalone`. |
| `retention_in_days` | `number` | `30` | Retention between 30 and 730 days. |
| `daily_quota_gb` | `number` | `-1` | Daily ingestion cap in GB; `-1` means unlimited, otherwise 0.1-5000. |
| `internet_ingestion_enabled` | `bool` | `false` | Allow ingestion over the public internet. |
| `internet_query_enabled` | `bool` | `false` | Allow queries over the public internet. |
| `local_authentication_disabled` | `bool` | `true` | Disable shared-key authentication in favour of Entra ID. |
| `tags` | `map(string)` | `{}` | Extra tags merged last; override standard keys. |

## Outputs

| Name | Description |
|---|---|
| `workspace_id` | Azure resource ID of the workspace. |
| `workspace_name` | Name of the workspace. |
| `workspace_customer_id` | Customer (workspace) ID used by agents. |

## Usage

```hcl
module "log_analytics" {
  source = "./modules/log-analytics"

  project             = "demo"
  environment         = "dev"
  name_prefix         = "acme-demo"
  location            = "eastus"
  resource_group_name = module.resource_group.resource_group_name

  retention_in_days = 30
  daily_quota_gb    = 5
}
```

## Cost and cleanup

Log Analytics bills per GB ingested and per GB-month retained beyond 31 days on `PerGB2018`; `daily_quota_gb` caps ingestion spend. `terraform destroy` deletes the workspace and all data in it immediately - export or archive anything you must keep first. A workspace deleted within 14 days can be recovered only while soft delete is active.

## Example

Runnable example: [examples/basic](examples/basic/README.md)
