# azure/resource-group

Single resource group `<name_prefix>-<environment>-rg` that anchors every other Azure module in an environment.

## What it creates

| Resource | Purpose |
|---|---|
| `azurerm_resource_group` | Resource group `<name_prefix>-<environment>-rg` in `location` with the standard tags. |

Minimum provider version: `hashicorp/azurerm ~> 4.0` (4.x removed several legacy arguments; this module only uses stable ones).

## Inputs

| Name | Type | Default | Description |
|---|---|---|---|
| `project` | `string` | n/a | Short project identifier applied to every tag. |
| `environment` | `string` | n/a | One of `dev`, `staging`, `prod`. |
| `name_prefix` | `string` | n/a | Prefix for the derived resource group name. |
| `location` | `string` | `"eastus"` | Azure region short name. |
| `tags` | `map(string)` | `{}` | Extra tags; override standard keys. |

## Outputs

| Name | Description |
|---|---|
| `resource_group_name` | Name of the resource group. |
| `resource_group_id` | Resource ID of the resource group. |
| `location` | Azure region of the resource group. |

## Usage

```hcl
module "rg" {
  source = "./modules/resource-group"

  project     = "payments"
  environment = "prod"
  name_prefix = "acme-payments"
  location    = "westeurope"
}
```

## Cost and cleanup

Resource groups are free. `terraform destroy` deletes the group only when it is empty; anything created outside Terraform inside the group also gets deleted with the group, so remove it first or move it out.

## Example

Runnable example: [examples/basic](examples/basic/README.md)
