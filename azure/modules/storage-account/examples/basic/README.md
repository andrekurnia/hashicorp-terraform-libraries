# azure/storage-account - basic example

Creates a resource group plus a private storage account `acmedemodevsa` with two containers, `data` and `logs`. Public network access and shared-key authorization are disabled, so the data plane is only reachable with an Entra ID identity from inside the network (private endpoint, or relax the two flags for a sandbox).

## Run it

```bash
cp terraform.tfvars.example terraform.tfvars
# change name_prefix to a globally unique value you own
terraform init
terraform plan
terraform apply
```

## Verify

```bash
az storage account show --name "$(terraform output -raw storage_account_name)" \
  --query '{Name:name,TLS:minimumTlsVersion,HttpsOnly:enableHttpsTrafficOnly,PublicNetwork:publicNetworkAccess,SharedKey:allowSharedKeyAccess,Versioning:isVersioningEnabled}' \
  --output json
az storage container list --account-name "$(terraform output -raw storage_account_name)" --auth-mode login -o table
```

Expected outputs:

- `resource_group_name` - `acme-demo-dev-rg`
- `storage_account_name` - `acmedemodevsa` (or your chosen prefix)
- `storage_account_id` - resource ID of the account
- `primary_blob_endpoint` - `https://acmedemodevsa.blob.core.windows.net/`
- `container_ids` - map with keys `data` and `logs`

The container list command succeeds only when your signed-in identity holds a data-plane role such as Storage Blob Data Reader on the account; grant it with `az role assignment create`.

## Destroy / cost

Storage is billed per GiB per month plus transactions; soft delete and versioning keep deleted blobs and their charges. `terraform destroy` removes the containers, the account and the resource group. If you uploaded blobs, they are deleted with the account.
