# standard-tags - basic example

Calls the `standard-tags` module and prints the merged tag map and derived name prefix. No provider or cloud account is needed.

## Run it

```bash
cp terraform.tfvars.example terraform.tfvars
terraform init
terraform plan
terraform apply -auto-approve
```

Expected `terraform apply` output (with the sample tfvars):

```text
name_prefix = "demo-app-dev"
tags = {
  "cost_center" = "cc-0000"
  "environment" = "dev"
  "managed_by"  = "terraform"
  "owner"       = "platform-team"
  "project"     = "demo"
}
```

## Verify

- `terraform output tags` shows `managed_by = "terraform"`.
- `terraform output name_prefix` returns `demo-app-dev`.

## Destroy / cost

```bash
terraform destroy -auto-approve
```

Nothing is created in any cloud, so cost is zero.
