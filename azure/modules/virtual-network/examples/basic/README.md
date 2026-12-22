# azure/virtual-network - basic example

Creates a resource group plus a VNet `10.20.0.0/16` with an `app` subnet (`10.20.1.0/24`, HTTPS from the internet) and a `data` subnet (`10.20.2.0/24`, PostgreSQL only from the app subnet). Each subnet has its own NSG with exactly one rule.

## Run it

```bash
cp terraform.tfvars.example terraform.tfvars
terraform init
terraform plan
terraform apply
```

## Verify

```bash
RG="$(terraform output -raw resource_group_name)"
az network vnet show --resource-group "$RG" --name "$(terraform output -raw vnet_name)" \
  --query '{Name:name,Space:addressSpace.addressPrefixes,Subnets:subnets[].{Name:name,Prefix:addressPrefix}}' --output json
terraform output subnet_ids
terraform output nsg_ids
az network nsg rule list --resource-group "$RG" --nsg-name acme-demo-dev-data-nsg \
  --query '[].{Name:name,Priority:priority,Port:destinationPortRange,Source:sourceAddressPrefix}' --output table
```

Expected outputs:

- `resource_group_name` - `acme-demo-dev-rg`
- `vnet_id` - resource ID of `acme-demo-dev-vnet`
- `vnet_name` - `acme-demo-dev-vnet`
- `address_space` - `["10.20.0.0/16"]`
- `subnet_names` - `{ app = "acme-demo-dev-app", data = "acme-demo-dev-data" }`
- `subnet_ids` / `nsg_ids` - map with keys `app` and `data`

## Destroy / cost

VNets, subnets and NSGs are free. `terraform destroy` removes the NSGs, rules and subnets, then the VNet and the resource group.
