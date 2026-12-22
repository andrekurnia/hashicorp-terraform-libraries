# per-env-prod

The production sibling of [../per-env-dev](../per-env-dev/README.md). Same module, different root: `environment = "prod"` is baked into this root, `criticality = "high"` is always merged, and the state file is separate so a dev change can never plan against production resources.

## Run it

```bash
cp terraform.tfvars.example terraform.tfvars
terraform init
terraform plan
terraform apply -auto-approve
```

## Verify

```bash
terraform output environment    # "prod"
terraform output name_prefix    # "demo-app-prod"
terraform output tags           # includes environment = "prod", criticality = "high"
terraform output deployment_id  # known after apply
```

Expected outputs: `environment`, `name_prefix`, `tags`, `deployment_id`.

## Destroy / cost

```bash
terraform destroy -auto-approve
```

Nothing is provisioned in a cloud, so cost is zero.
