# azure/linux-vm - basic example

Builds a resource group, a VNet with one `app` subnet and a private Ubuntu 22.04 VM named `acme-demo-dev-app`. By default the VM has no public IP and no inbound NSG rules. To reach it over SSH, set `create_public_ip = true` and `allowed_ssh_cidrs = ["<your-public-ip>/32"]`, or reach it privately through Bastion or a VPN.

## Run it

```bash
cp terraform.tfvars.example terraform.tfvars
# put your own public key into ssh_public_key
terraform init
terraform plan
terraform apply
```

## Verify

```bash
RG="$(terraform output -raw resource_group_name)"
az vm show --resource-group "$RG" --name "$(terraform output -raw vm_name)" \
  --query '{Name:name,Size:hardwareProfile.vmSize,SecurityType:securityProfile.securityType,DisablePassword:osProfile.linuxConfiguration.disablePasswordAuthentication}' \
  --output json
terraform output private_ip_address
terraform output public_ip_address
```

Expected outputs:

- `resource_group_name` - `acme-demo-dev-rg`
- `vm_name` - `acme-demo-dev-app`
- `vm_id` - `/subscriptions/<SUBSCRIPTION_ID>/resourceGroups/acme-demo-dev-rg/providers/Microsoft.Compute/virtualMachines/acme-demo-dev-app`
- `private_ip_address` - an address in `10.20.1.0/24`
- `public_ip_address` - `null` with default settings
- `network_security_group_id` - resource ID of `acme-demo-dev-app-nsg`
- `subnet_id` - resource ID of the `app` subnet

When you enable the public IP and allow your `/32`, connect with `ssh azureuser@$(terraform output -raw public_ip_address)`.

## Destroy / cost

The VM bills per second while allocated plus the StandardSSD OS disk; a public IP adds an hourly charge. `terraform destroy` deletes the VM, NIC, NSG and public IP, then the subnet, VNet and resource group created here.
