# azure/virtual-network

Virtual network `<name_prefix>-<environment>-vnet` with a map of subnets and one network security group per subnet, each carrying its own rules.

## What it creates

| Resource | Purpose |
|---|---|
| `azurerm_virtual_network` | VNet with the supplied address spaces. |
| `azurerm_subnet` | One subnet per entry of `subnets`, named `<name_prefix>-<environment>-<key>`. |
| `azurerm_network_security_group` | One NSG per subnet, named `<name_prefix>-<environment>-<key>-nsg`. |
| `azurerm_network_security_rule` | One rule per entry of a subnet's `nsg_rules`. |
| `azurerm_subnet_network_security_group_association` | Associates each subnet with its NSG. |

Minimum provider version: `hashicorp/azurerm ~> 4.0`. Rules are standalone `azurerm_network_security_rule` resources because 4.x removed inline `security_rule` blocks from NSGs (and mixing inline rules with standalone rules causes conflicts).

## Inputs

| Name | Type | Default | Description |
|---|---|---|---|
| `project` | `string` | n/a | Short project identifier applied to every tag. |
| `environment` | `string` | n/a | One of `dev`, `staging`, `prod`. |
| `name_prefix` | `string` | n/a | Prefix for VNet, subnet and NSG names. |
| `location` | `string` | `"eastus"` | Azure region. |
| `resource_group_name` | `string` | n/a | Resource group for all resources. |
| `vnet_address_space` | `list(string)` | `["10.20.0.0/16"]` | VNet address spaces. |
| `subnets` | `map(object)` | n/a | Subnets keyed by short name; attributes `address_prefixes`, optional `service_endpoints`, optional `nsg_rules` map (`priority`, `direction`, `access`, `protocol`, `source_port_range`, `destination_port_range`, `source_address_prefix`, `destination_address_prefix`). |
| `tags` | `map(string)` | `{}` | Extra tags; override standard keys. |

## Outputs

| Name | Description |
|---|---|
| `vnet_id` | Resource ID of the VNet. |
| `vnet_name` | Name of the VNet. |
| `address_space` | VNet address spaces. |
| `subnet_ids` | Map of subnet key to subnet resource ID. |
| `subnet_names` | Map of subnet key to subnet name. |
| `nsg_ids` | Map of subnet key to NSG resource ID. |

## Usage

```hcl
module "vnet" {
  source = "./modules/virtual-network"

  project             = "payments"
  environment         = "prod"
  name_prefix         = "acme-payments"
  location            = "westeurope"
  resource_group_name = module.rg.resource_group_name

  subnets = {
    app = {
      address_prefixes = ["10.20.1.0/24"]
      nsg_rules = {
        allow-https = {
          priority               = 100
          protocol               = "Tcp"
          destination_port_range = "443"
          source_address_prefix  = "Internet"
        }
      }
    }
    data = {
      address_prefixes = ["10.20.2.0/24"]
      nsg_rules = {
        postgres-from-app = {
          priority               = 100
          protocol               = "Tcp"
          destination_port_range = "5432"
          source_address_prefix  = "10.20.1.0/24"
        }
      }
    }
  }
}
```

NSGs only allow what you list; Azure also evaluates default rules (for example allow VNet-internal and deny inbound from the internet at priority 65000). Rules you list must use priorities 100-4096, unique per subnet.

## Cost and cleanup

Virtual networks, subnets and NSGs are free. `terraform destroy` removes them in dependency order; subnets that still hold private endpoints, NICs or service associations outside this module block the delete until those are removed.

## Example

Runnable example: [examples/basic](examples/basic/README.md)
