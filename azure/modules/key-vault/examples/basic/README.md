# azure/key-vault - basic example

Creates a resource group and a key vault `acme-demo-dev-kv` with RBAC authorization, purge protection, public network access disabled and a default-deny firewall. Add your own `/32` to `allowed_ip_ranges` if you want to manage secrets from your workstation with the CLI.

## Run it

```bash
cp terraform.tfvars.example terraform.tfvars
# change name_prefix to a globally unique value you own
# optional: set allowed_ip_ranges = ["<your-public-ip>/32"]
terraform init
terraform plan
terraform apply
```

## Verify

```bash
az keyvault show --name "$(terraform output -raw key_vault_name)" \
  --query '{Name:name,Uri:properties.vaultUri,Rbac:properties.enableRbacAuthorization,PurgeProtection:properties.enablePurgeProtection,PublicNetwork:properties.publicNetworkAccess,DefaultAction:properties.networkAcls.defaultAction}' \
  --output json
```

Expected outputs:

- `resource_group_name` - `acme-demo-dev-rg`
- `key_vault_name` - `acme-demo-dev-kv` (or your chosen prefix)
- `key_vault_id` - resource ID of the vault
- `key_vault_uri` - `https://acme-demo-dev-kv.vault.azure.net/`

To store a secret, grant your identity `Key Vault Secrets Officer` on the vault and allow your IP:

```bash
az role assignment create --role "Key Vault Secrets Officer" \
  --assignee "$(az ad signed-in-user show --query id -o tsv)" \
  --scope "$(terraform output -raw key_vault_id)"
az keyvault secret set --vault-name "$(terraform output -raw key_vault_name)" --name demo --value "changeme"
```

## Destroy / cost

Vault operations cost fractions of a cent; standard SKU has no fixed fee. Purge protection is on: `terraform destroy` soft-deletes the vault and keeps the name reserved for 90 days, so recreating it with the same name immediately fails. For a throwaway vault, set `purge_protection_enabled = false` in the module call before applying.
