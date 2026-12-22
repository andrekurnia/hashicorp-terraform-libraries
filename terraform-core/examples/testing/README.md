# testing

Root module with a native `terraform test` suite in [tests/standard_tags.tftest.hcl](tests/standard_tags.tftest.hcl). The tests plan the configuration offline (no provider or credentials) and assert on merged tags, override order and variable validation.

## Run it

```bash
cp terraform.tfvars.example terraform.tfvars
terraform init
terraform plan
terraform apply -auto-approve
```

Run the test suite:

```bash
terraform test
```

Expected test output: `Success! 3 passed, 0 failed.`

## Verify

```bash
terraform output name_prefix    # "demo-app-dev"
terraform output tags           # includes managed_by = "terraform"
terraform output label          # { name = "demo-app-dev", tags = { ... } }
```

Expected outputs: `tags`, `name_prefix`, `label`. See [docs/06-testing.md](../../docs/06-testing.md) for how the `run` blocks and `expect_failures` work.

## Destroy / cost

```bash
terraform destroy -auto-approve
```

No cloud resources are created, so cost is zero.
