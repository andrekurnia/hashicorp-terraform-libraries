# github - repository hardening example

Composes the three github modules into one guarded repository: a private squash-only repository `acme-demo-dev`, branch protection on `main` with `ci / validate` required, and a `acme-demo-dev-developers` team with push access to it.

## Architecture

```text
github_owner (organisation)
  +-- repository           acme-demo-dev (private, auto_init, Dependabot on)
  |     +-- branch_protection  main: admins enforced, reviews, status check "ci / validate"
  +-- team                 acme-demo-dev-developers
        +-- membership     member_username -> member
        +-- repository     acme-demo-dev -> push
```

## Run it

```bash
export GITHUB_TOKEN="<organisation owner token: repo + admin:org>"
cp terraform.tfvars.example terraform.tfvars
# replace github_owner and member_username with real values
terraform init
terraform plan
terraform apply
```

What you should see: 6 resources added (repository, vulnerability alerts, branch protection, team, team membership, team repository).

## Verify

```bash
gh repo view "$(terraform output -raw repository_full_name)" --json visibility,deleteBranchOnMerge,squashMergeAllowed,mergeCommitAllowed
gh api "repos/$(terraform output -raw repository_full_name)/branches/main/protection" \
  --jq '{admins: .enforce_admins.enabled, checks: .required_status_checks.contexts}'
gh api "orgs/<github_owner>/teams/$(terraform output -raw team_slug)/repos" --jq '.[] | "\(.name): \(.permissions.push)"'
```

Expected outputs:

- `repository_full_name` - `<github_owner>/acme-demo-dev`
- `repository_html_url` - `https://github.com/<github_owner>/acme-demo-dev`
- `default_branch` - `main`
- `branch_pattern` - `main`
- `enforce_admins` - `true`
- `team_name` - `acme-demo-dev-developers`
- `team_slug` - `acme-demo-dev-developers`

The repository is `PRIVATE`, merge commits disabled, branch deletion on merge enabled; the protection shows admins enforced and the check `ci / validate`; the team has push permission on the repository.

## Destroy / cost

Free on GitHub Free for a private repository with collaborators. Branch protection on private repositories requires GitHub Pro, Team or Enterprise. `terraform destroy` deletes the repository (all code and history), the protection rule and the team; that cannot be undone.

## Read it

- [github/README.md](../../README.md)
- [use-cases/mid/M1.8-github-org-guardrails.md](../../../use-cases/mid/M1.8-github-org-guardrails.md)
