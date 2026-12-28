# azure/log-analytics - basic example

Creates resource group `acme-demo-dev-rg` and a Log Analytics workspace `acme-demo-dev-law` with 30-day retention, a 5 GB daily cap, shared-key authentication disabled and public ingestion/query disabled.

## Run it

```bash
cp terraform.tfvars.example terraform.tfvars
terraform init
terraform plan
terraform apply
```

`plan` shows 2 resources to add: the resource group and the workspace.

## Verify

```bash
az monitor log-analytics workspace show \
  --resource-group "$(terraform output -raw resource_group_name)" \
  --workspace-name "$(terraform output -raw workspace_name)" \
  --query '{Name:name,Sku:sku.name,Retention:retentionInDays,Quota:workspaceCapping.dailyQuotaGb,PublicIngest:publicNetworkAccessForIngestion,PublicQuery:publicNetworkAccessForQuery,LocalAuth:features.disableLocalAuth}' \
  --output json
```

Expected outputs:

- `resource_group_name` - `acme-demo-dev-rg`
- `workspace_id` - Azure resource ID of the workspace
- `workspace_name` - `acme-demo-dev-law`
- `workspace_customer_id` - GUID that agents use to identify the workspace

The workspace shows `PublicIngest: Disabled`, `PublicQuery: Disabled`, `LocalAuth: true` (local auth disabled) and a 5 GB daily cap. Without a private link scope, ingestion and queries fail until you add one or re-enable the flags.

## Destroy / cost

The workspace itself is free while no data is ingested; storage beyond 31 days and ingestion are billed per GB. `terraform destroy` deletes the resource group, the workspace and all data in it.
