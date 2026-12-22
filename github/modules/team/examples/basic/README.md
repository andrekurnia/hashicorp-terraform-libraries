# github/team - basic example

Creates team `acme-demo-dev-developers` in organisation `<github_owner>` with one member (role `member`). The username must already belong to the organisation.

## Run it

```bash
export GITHUB_TOKEN="<organisation owner token with admin:org>"
cp terraform.tfvars.example terraform.tfvars
# replace github_owner and member_username with real values
terraform init
terraform plan
terraform apply
```

## Verify

```bash
gh api "orgs/<github_owner>/teams/$(terraform output -raw team_slug)" --jq '{name, slug, privacy}'
gh api "orgs/<github_owner>/teams/$(terraform output -raw team_slug)/members" --jq '.[].login'
```

Expected outputs:

- `team_name` - `acme-demo-dev-developers`
- `team_slug` - `acme-demo-dev-developers`
- `member_count` - `1`
- `team_id` - numeric team identifier assigned by GitHub

The members endpoint lists the username you supplied in `member_username`.

## Destroy / cost

Free for public repositories; teams with access to private repositories need GitHub Team or Enterprise. `terraform destroy` deletes the team and its memberships; it does not remove users from the organisation.

Back to the module: [../../README.md](../../README.md)
