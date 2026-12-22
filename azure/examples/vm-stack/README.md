# azure/vm-stack - private VM stack example

Composes the `resource-group`, `virtual-network` and `linux-vm` modules into one root: a resource group, a VNet `10.30.0.0/16` with an `app` subnet `10.30.1.0/24`, and a private Ubuntu 22.04 VM `acme-demo-dev-app` with SSH-key-only login and Trusted Launch.

By default the VM has no public IP and no inbound rules. To open SSH, set `create_public_ip = true` and `allowed_ssh_cidrs = ["<your-public-ip>/32"]`, or reach the private address through Bastion or a site-to-site VPN.

## Run it

```bash
cp terraform.tfvars.example terraform.tfvars
# replace ssh_public_key with your own public key
terraform init
terraform plan
terraform apply
```

## Verify

```bash
RG="$(terraform output -raw resource_group_name)"
az vm show --resource-group "$RG" --name "$(terraform output -raw vm_name)" \
  --query '{Name:name,Size:hardwareProfile.vmSize,SecurityType:securityProfile.securityType,PrivateIp:privateIps[0]}' \
  --output json
az network vnet subnet list --resource-group "$RG" --vnet-name acme-demo-dev-vnet -o table
```

Expected outputs:

- `resource_group_name` - `acme-demo-dev-rg`
- `vnet_id` - resource ID of `acme-demo-dev-vnet`
- `subnet_id` - resource ID of `acme-demo-dev-app`
- `vm_id` - resource ID of the virtual machine
- `vm_name` - `acme-demo-dev-app`
- `vm_private_ip` - an address in `10.30.1.0/24`
- `vm_public_ip` - `null` with default settings

## Destroy / cost

The VM bills per second while allocated plus its StandardSSD OS disk; an optional public IP adds a small hourly charge. `terraform destroy` removes the VM, NIC, NSG, subnet, VNet and resource group from this single root, so there is no ordering to worry about. See [M1.2](../../../use-cases/mid/M1.2-azure-private-app-stack.md) for the guided walkthrough.
