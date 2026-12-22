# workspaces

Single root, environment selected by `terraform.workspace`. The `default` workspace behaves like `dev`; `staging` and `prod` have their own configuration and their own state. Compare this with [../per-env-dev](../per-env-dev/README.md), which uses one root per environment. [docs/03-workspaces-vs-per-env.md](../../docs/03-workspaces-vs-per-env.md) explains the trade-offs.

## Run it

```bash
cp terraform.tfvars.example terraform.tfvars
terraform init

terraform plan                                  # default workspace behaves like dev
terraform apply -auto-approve

terraform workspace new staging
terraform apply -auto-approve

terraform workspace new prod
terraform apply -auto-approve
```

## Verify

```bash
terraform workspace list                        # default, staging, prod
terraform output environment                    # "prod" while prod is selected
terraform output name_prefix                    # "demo-app-prod"
terraform output tags                           # includes criticality = "high" in prod
terraform workspace select staging
terraform output name_prefix                    # "demo-app-staging"
```

Expected outputs: `environment`, `name_prefix`, `tags`.

## Destroy / cost

Destroy every workspace's resources before removing the workspaces:

```bash
terraform destroy -auto-approve                 # in prod
terraform workspace select staging && terraform destroy -auto-approve
terraform workspace select default && terraform destroy -auto-approve
terraform workspace select default
terraform workspace delete prod
terraform workspace delete staging
```

No cloud resources exist, so cost is zero.
