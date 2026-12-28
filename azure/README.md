# azure

Reusable Terraform modules, runnable examples and a provider guide for Microsoft Azure (`hashicorp/azurerm ~> 4.0`).

## What it manages

| Area | Modules |
|---|---|
| Foundation | Resource group per environment. |
| Network | Virtual network with mapped subnets, per-subnet NSGs, fine-grained rules and associations. |
| Compute | Hardened Ubuntu 22.04 VM with SSH-key-only login, Trusted Launch and an NSG that allows only listed SSH sources. |
| Storage | Private, TLS-only storage account with versioning, soft delete, Entra-only auth and private containers. |
| Secrets | RBAC-authorized, firewall-restricted key vault with purge protection and Secrets User assignments. |
| Monitoring | Hardened Log Analytics workspace: shared-key auth disabled, public ingestion/query off, 30-day retention floor and optional daily cap. |

The `examples/vm-stack` root composes the resource group, network and VM modules into one private stack.

Provider version note: this pack pins `~> 4.0`. azurerm 5.x exists and requires reviewing the 5.0 upgrade guide (it removes more deprecated arguments and changes some defaults). Upgrade deliberately with `terraform init -upgrade` and `terraform validate` on every root.

## Authentication

Never put client secrets in `terraform.tfvars` or CI variables. Pick one of these short-lived sources:

- **Local development:** `az login` (optionally `az account set --subscription <SUBSCRIPTION_ID>`). The provider reuses the Azure CLI session.
- **CI / GitHub Actions:** workload identity federation with `azure/login@v2` (`permissions: id-token: write`, `client-id`, `tenant-id`, `subscription-id`). The app registration's federated credential trusts the repository's protected branch or environment; no client secret exists. The same variables map to `ARM_CLIENT_ID`, `ARM_TENANT_ID` and `ARM_SUBSCRIPTION_ID` for the provider.
- **Azure-hosted runners:** a user-assigned managed identity attached to the runner or agent pool.

The provider block only needs `features {}`; credentials come from the environment.

## Region and naming conventions

- Choose the region once per root with `location` (short names: `eastus`, `westeurope`, `southeastasia`). Modules never hardcode a region.
- Resource groups are `<name_prefix>-<environment>-rg`. Inside them: VNet `<name_prefix>-<environment>-vnet`, subnets `<name_prefix>-<environment>-<key>`, NSGs `<name_prefix>-<environment>-<key>-nsg`, VM `<name_prefix>-<environment>-<vm_suffix>`.
- Storage accounts use alphanumerics only (`<name_prefix><environment><suffix>`, max 24) and key vaults use `<name_prefix>-<environment>-kv` (max 24). Both are globally unique, so keep an organisation hint in `name_prefix`.
- Standard tags on every resource: `project`, `environment`, `managed_by = "terraform"`. Pass `tags` to add or override keys.
- Availability: single-region by default. For zone-redundant designs use `account_replication_type = "ZRS"`/`"GZRS"` and availability-zone VM sizes.

## Modules

| Module | Purpose | README |
|---|---|---|
| `resource-group` | Resource group `<name_prefix>-<environment>-rg`. | [modules/resource-group](modules/resource-group/README.md) |
| `virtual-network` | VNet, subnets map, NSG per subnet, standalone rules and associations. | [modules/virtual-network](modules/virtual-network/README.md) |
| `linux-vm` | Private Ubuntu 22.04 VM, Trusted Launch, SSH-key-only, NSG for listed CIDRs. | [modules/linux-vm](modules/linux-vm/README.md) |
| `storage-account` | Hardened storage account, Entra-only auth, versioning, private containers. | [modules/storage-account](modules/storage-account/README.md) |
| `key-vault` | RBAC key vault with firewall, purge protection and Secrets User grants. | [modules/key-vault](modules/key-vault/README.md) |
| `log-analytics` | Log Analytics workspace with Entra-only auth, private ingestion/query defaults, retention and quota guardrails. | [modules/log-analytics](modules/log-analytics/README.md) |

## Examples

| Example | Focus | README |
|---|---|---|
| `resource-group` basic | One resource group. | [modules/resource-group/examples/basic](modules/resource-group/examples/basic/README.md) |
| `virtual-network` basic | VNet in `10.20.0.0/16` with `app` and `data` subnets and NSG rules. | [modules/virtual-network/examples/basic](modules/virtual-network/examples/basic/README.md) |
| `linux-vm` basic | Resource group + VNet + private Ubuntu VM. | [modules/linux-vm/examples/basic](modules/linux-vm/examples/basic/README.md) |
| `storage-account` basic | Private storage account with two containers. | [modules/storage-account/examples/basic](modules/storage-account/examples/basic/README.md) |
| `key-vault` basic | RBAC key vault with default-deny firewall. | [modules/key-vault/examples/basic](modules/key-vault/examples/basic/README.md) |
| `log-analytics` basic | Resource group + hardened workspace with a 5 GB daily cap. | [modules/log-analytics/examples/basic](modules/log-analytics/examples/basic/README.md) |
| `vm-stack` | Resource group + VNet + private VM in one root. | [examples/vm-stack](examples/vm-stack/README.md) |

## Before you apply

- [ ] `az account show` (or `ARM_SUBSCRIPTION_ID` in CI) points at the intended subscription.
- [ ] Resource providers are registered: `Microsoft.Compute`, `Microsoft.Network`, `Microsoft.Storage`, `Microsoft.KeyVault`.
- [ ] `location` actually offers the chosen `vm_size`; some sizes are region-restricted or need quota.
- [ ] `name_prefix` is unique enough for globally named resources (storage account, key vault).
- [ ] `ssh_public_key` is your own public key; no private key ever passes through Terraform.
- [ ] State backend configured for shared environments; see [backend.tf.example](backend.tf.example).
- [ ] Cost and cleanup understood: VMs bill while allocated; purge-protected vaults keep their name reserved after destroy.

## Backend template

Copy [backend.tf.example](backend.tf.example) into a root and replace the placeholders with your state storage account details.

## Troubleshooting

| Symptom | Cause | Fix |
|---|---|---|
| `AuthorizationFailed` | Identity lacks a role on the subscription or resource group. | Grant Contributor (or narrower) at the right scope; for state, Storage Blob Data Contributor on the container. |
| `StorageAccountAlreadyTaken` | Storage account names are globally unique. | Change `name_prefix` or `storage_suffix`. |
| `VaultAlreadyExists` / `soft-deleted` on create | A soft-deleted vault still holds the name. | Recover it (`az keyvault recover`) or pick another `name_prefix`; purge only if you disabled purge protection. |
| `SkuNotAvailable` / `AllocationFailed` | VM size unavailable or quota exhausted in the region. | Choose a size available in that region or request quota. |
| `TrustedLaunchNotSupported` or secure boot error | Image is not generation 2. | Keep the default `22_04-lts-gen2` SKU or set `secure_boot_enabled`/`vtpm_enabled` to false for older images. |
| `PublicIPAddressCannotBeDeleted` on VM destroy | Public IP is still attached outside Terraform. | Remove the attachment or manage the IP in the same root; this pack attaches it in the same module. |
| `az storage container list` returns `KeyBasedAuthenticationNotPermitted` | Shared-key auth is disabled by design. | Use `--auth-mode login` with a data-plane role such as Storage Blob Data Reader. |
| `SubscriptionNotFound` | Wrong or unset `ARM_SUBSCRIPTION_ID` / `az` context. | `az account set --subscription <SUBSCRIPTION_ID>`. |

## Extending

- Add modules by copying the layout of an existing one (`main.tf`, `variables.tf`, `outputs.tf`, `versions.tf`, `README.md`, `examples/basic/`) and keeping the same naming, tagging and validation conventions.
- Add `tests/<name>.tftest.hcl` with `mock_provider "azurerm" {}` for plan-time behaviour and variable validation; `terraform test` runs them without credentials (see `modules/log-analytics/tests/` for an example).
- Compose new stacks in `examples/` with `../../modules/<name>` sources, as [vm-stack](examples/vm-stack/README.md) does.
- For Azure-specific features (private endpoints, Bastion, AKS) create new modules rather than growing the existing ones; keep each module single-purpose.
- Related guides: [terraform-core](../terraform-core/README.md) and the use cases in [use-cases/](../use-cases/README.md).
