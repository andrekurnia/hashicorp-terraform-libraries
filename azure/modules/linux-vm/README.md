# azure/linux-vm

Hardened Ubuntu 22.04 virtual machine with SSH-key-only login, Trusted Launch, boot diagnostics, no public IP by default and an NSG that only allows SSH from CIDRs you list.

## What it creates

| Resource | Purpose |
|---|---|
| `azurerm_network_interface` | NIC in the given subnet with a dynamic private IP. |
| `azurerm_public_ip` | Optional Standard static public IP (`create_public_ip = true`). |
| `azurerm_network_security_group` + rules | `<name_prefix>-<environment>-<vm_suffix>-nsg`; one TCP 22 allow rule per entry of `allowed_ssh_cidrs`, nothing else. |
| `azurerm_network_interface_security_group_association` | Attaches the NSG to the NIC. |
| `azurerm_linux_virtual_machine` | Ubuntu 22.04 LTS gen2 VM with password authentication disabled, Trusted Launch (`secure_boot_enabled`, `vtpm_enabled`) and managed boot diagnostics. |

Minimum provider version: `hashicorp/azurerm ~> 4.0`. Generation-2 images are required for Trusted Launch; the default Ubuntu 22.04 gen2 image supports it.

## Inputs

| Name | Type | Default | Description |
|---|---|---|---|
| `project` | `string` | n/a | Short project identifier applied to every tag. |
| `environment` | `string` | n/a | One of `dev`, `staging`, `prod`. |
| `name_prefix` | `string` | n/a | Prefix for VM, NIC, NSG and public IP names. |
| `location` | `string` | `"eastus"` | Azure region. |
| `resource_group_name` | `string` | n/a | Resource group for all resources. |
| `vm_suffix` | `string` | `"app"` | Suffix distinguishing VMs sharing a prefix. |
| `vm_size` | `string` | `"Standard_B1s"` | Azure VM size. |
| `admin_username` | `string` | `"azureuser"` | Local admin user name. |
| `ssh_public_key` | `string` | n/a | OpenSSH public key for the admin user. |
| `subnet_id` | `string` | n/a | Subnet the NIC attaches to. |
| `create_public_ip` | `bool` | `false` | Attach a Standard static public IP. |
| `allowed_ssh_cidrs` | `list(string)` | `[]` | Source CIDRs allowed to reach TCP 22. |
| `image_publisher` | `string` | `"Canonical"` | Image publisher. |
| `image_offer` | `string` | `"0001-com-ubuntu-server-jammy"` | Image offer. |
| `image_sku` | `string` | `"22_04-lts-gen2"` | Image SKU. |
| `image_version` | `string` | `"latest"` | Image version. |
| `os_disk_size_gb` | `number` | `30` | OS disk size in GiB. |
| `tags` | `map(string)` | `{}` | Extra tags; override standard keys. |

## Outputs

| Name | Description |
|---|---|
| `vm_id` | Resource ID of the VM. |
| `vm_name` | Name of the VM. |
| `private_ip_address` | Private IP of the NIC. |
| `public_ip_address` | Public IP, or null when no public IP is attached. |
| `network_security_group_id` | Resource ID of the NSG. |

## Usage

```hcl
module "vm" {
  source = "./modules/linux-vm"

  project             = "payments"
  environment         = "prod"
  name_prefix         = "acme-payments"
  location            = "westeurope"
  resource_group_name = module.rg.resource_group_name
  subnet_id           = module.vnet.subnet_ids["app"]
  ssh_public_key      = file("~/.ssh/id_ed25519.pub")
  create_public_ip    = true
  allowed_ssh_cidrs   = ["203.0.113.10/32"]
}
```

With defaults (`create_public_ip = false`, `allowed_ssh_cidrs = []`) the VM has no public address and no inbound rules; reach it through Azure Bastion, a VPN, Azure Arc or a jump host in the same VNet.

## Cost and cleanup

Billed per second while allocated (VM size plus the StandardSSD OS disk); a Standard public IP has a small hourly charge. Boot diagnostics storage is negligible. `terraform destroy` deletes the VM, NIC, NSG and public IP; if the VM was created inside the resource group module, destroy the VM root before the resource group root.

## Example

Runnable example: [examples/basic](examples/basic/README.md)
