# aws/github-oidc-role - basic example

Creates the GitHub Actions OIDC provider (once per account) and a role that `example-org/example-repo` can assume from the `main` branch or the `production` environment. The role carries one harmless inline policy (`s3:ListAllMyBuckets`) so you can test the trust from a workflow.

## Run it

```bash
cp terraform.tfvars.example terraform.tfvars
# replace github_repository with your own owner/name
terraform init
terraform plan
terraform apply
```

## Verify

```bash
aws iam get-role --role-name "$(terraform output -raw role_name)" \
  --query 'Role.AssumeRolePolicyDocument' --output json
terraform output allowed_subjects
```

Expected outputs:

- `role_name` - `acme-demo-dev-deploy`
- `role_arn` - `arn:aws:iam::<ACCOUNT_ID>:role/acme-demo-dev-deploy`
- `oidc_provider_arn` - `arn:aws:iam::<ACCOUNT_ID>:oidc-provider/token.actions.githubusercontent.com`
- `allowed_subjects` - `["repo:example-org/example-repo:ref:refs/heads/main", "repo:example-org/example-repo:environment:production"]`

From the repository, a workflow with `permissions: id-token: write` and `aws-actions/configure-aws-credentials@v4` targeting `role_arn` should obtain temporary credentials; a workflow in any other repository is rejected.

## Destroy / cost

IAM roles, inline policies and OIDC providers are free. `terraform destroy` removes the role and the provider; if another stack still trusts the provider, remove the provider from this root first (`create_oidc_provider = false` with the existing provider ARN).
