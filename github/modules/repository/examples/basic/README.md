# github/repository - basic example

Creates private repository `<github_owner>/acme-demo-dev` with a Terraform `.gitignore` initial commit, squash-only merges, automatic branch deletion after merge, topics `managed-by-terraform`, `project-demo` and `environment-dev`, and Dependabot alerts enabled.

## Run it

```bash
export GITHUB_TOKEN="<token with repo administration on the owner>"
cp terraform.tfvars.example terraform.tfvars
# replace github_owner with your user or organisation
terraform init
terraform plan
terraform apply
```

## Verify

```bash
gh repo view "$(terraform output -raw repository_full_name)" \
  --json name,visibility,defaultBranchRef,hasWikiEnabled,hasProjectsEnabled,deleteBranchOnMerge,mergeCommitAllowed,squashMergeAllowed,rebaseMergeAllowed
gh api "repos/$(terraform output -raw repository_full_name)/topics" --jq '.names'
```

Expected outputs:

- `repository_name` - `acme-demo-dev`
- `repository_full_name` - `<github_owner>/acme-demo-dev`
- `repository_html_url` - `https://github.com/<github_owner>/acme-demo-dev`
- `default_branch` - `main`
- `vulnerability_alerts_enabled` - `true`

`gh repo view` shows `PRIVATE`, merge commits and rebase disabled, squash enabled, wiki and projects off, and the topics list contains the three standard topics.

## Destroy / cost

Free for private repositories on GitHub Free. `terraform destroy` deletes the repository and all of its content; that cannot be undone.

Back to the module: [../../README.md](../../README.md)
