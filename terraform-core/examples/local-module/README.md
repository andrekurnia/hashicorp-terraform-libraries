# local-module

First Terraform root module: it calls a local child module (`terraform-core/modules/standard-tags`), uses `locals`, `for_each` over a set, and exports outputs. No cloud provider or credentials are required; `terraform_data` keeps everything inside Terraform state.

## Run it

```bash
cp terraform.tfvars.example terraform.tfvars
terraform init
terraform plan
terraform apply -auto-approve
```

`terraform plan` before the first apply shows three `terraform_data.service` instances (keyed `api`, `scheduler`, `worker`) to be created.

## Verify

```bash
terraform output name_prefix     # "demo-app-dev"
terraform output service_names   # { "api" = "demo-app-dev-api", ... }
terraform output tags            # includes managed_by = "terraform"
terraform state list             # shows module.standard_tags.* not stored, only 3 terraform_data resources
```

- Change `environment` to `staging` in `terraform.tfvars` and re-run `terraform plan`: instance `input.name` values change in place and are updated on apply.
- Try `environment = "qa"`: the variable validation rejects it with a clear error before any plan is produced.

## Expected outputs

- `tags` - merged tag map from the child module.
- `name_prefix` - derived name prefix.
- `service_names` - map of service key to generated name.

## Destroy / cost

```bash
terraform destroy -auto-approve
```

No cloud resources exist, so cost is zero. Removing the state file afterwards is safe once the destroy completes.
