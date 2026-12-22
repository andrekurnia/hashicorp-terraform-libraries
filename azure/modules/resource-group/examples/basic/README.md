# azure/resource-group - basic example

Creates one resource group `acme-demo-dev-rg` in `eastus`. Authentication uses the standard Azure CLI login (`az login`) or a service principal configured through environment variables; the provider block needs no credentials.

## Run it

```bash
cp terraform.tfvars.example terraform.tfvars
terraform init
terraform plan
terraform apply
```

## Verify

```bash
az group show --name "$(terraform output -raw resource_group_name)" \
  --query '{Name:name,Location:location,Tags:tags}' --output json
```

Expected outputs:

- `resource_group_name` - `acme-demo-dev-rg`
- `resource_group_id` - `/subscriptions/<SUBSCRIPTION_ID>/resourceGroups/acme-demo-dev-rg`
- `location` - `eastus`

## Destroy / cost

Resource groups cost nothing. `terraform destroy` removes the group. If you created anything inside it by hand, delete or move that first because destroying the group would delete it too.
