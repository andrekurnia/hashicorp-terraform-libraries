# github/branch-protection - basic example

Protects `main` on existing repository `<github_owner>/acme-demo-dev` (create it first with the [repository example](../../../repository/examples/basic/README.md)): administrators enforced, force pushes and deletions blocked, linear history, one approving review, and the status check `ci / validate` required.

## Run it

```bash
export GITHUB_TOKEN="<token with repo administration on the owner>"
cp terraform.tfvars.example terraform.tfvars
# replace github_owner and repository with your values
terraform init
terraform plan
terraform apply
```

## Verify

```bash
gh api "repos/<github_owner>/$(terraform output -raw repository)/branches/main/protection" \
  --jq '{enforce_admins: .enforce_admins.enabled, force_pushes: .allow_force_pushes.enabled, deletions: .allow_deletions.enabled, reviews: .required_pull_request_reviews.required_approving_review_count, checks: .required_status_checks.contexts}'
```

Expected outputs:

- `branch_protection_id` - GitHub identifier of the protection rule
- `branch_pattern` - `main`
- `repository` - `acme-demo-dev`
- `enforce_admins` - `true`

The API response shows `enforce_admins: true`, `force_pushes: false`, `deletions: false`, `reviews: 1` and `checks: ["ci / validate"]`.

## Destroy / cost

Branch protection on a private repository needs GitHub Pro, Team or Enterprise. `terraform destroy` removes the protection rule only; branches and commits are untouched.

Back to the module: [../../README.md](../../README.md)
