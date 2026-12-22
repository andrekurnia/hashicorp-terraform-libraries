# per-env-dev

One root module per environment: this folder is the `dev` deployment and its sibling [../per-env-prod](../per-env-prod/README.md) is `prod`. Both call the shared module `terraform-core/modules/standard-tags`; each root keeps its own small tfvars file and its own state.

## Run it

```bash
cp terraform.tfvars.example terraform.tfvars
terraform init
terraform plan
terraform apply -auto-approve
```

## Verify

```bash
terraform output environment    # "dev"
terraform output name_prefix    # "demo-app-dev"
terraform output tags           # includes environment = "dev" and managed_by = "terraform"
terraform output deployment_id  # known after apply
```

Expected outputs: `environment`, `name_prefix`, `tags`, `deployment_id`.

## Destroy / cost

```bash
terraform destroy -auto-approve
```

Nothing is provisioned in a cloud, so cost is zero.
