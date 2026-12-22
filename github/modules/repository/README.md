# github/repository

Hardened GitHub repository `<name_prefix>-<environment>` (or `repo_name`): private by default, squash-merge only, merged branches deleted, wiki and projects off, topics applied, Dependabot alerts on.

## What it creates

| Resource | Purpose |
|---|---|
| `github_repository` | Repository with `visibility` (`private` or `internal`), `auto_init = true`, `allow_squash_merge = true`, `allow_merge_commit = false`, `allow_rebase_merge = false`, `allow_auto_merge = false`, `delete_branch_on_merge = true`, `has_wiki = false`, `has_projects = false`, optional `gitignore_template` and topics `managed-by-terraform`, `project-<project>`, `environment-<environment>` plus `topics`. |
| `github_repository_vulnerability_alerts` | Dependabot alerts on the repository when `vulnerability_alerts = true`. |

Minimum provider version: `integrations/github ~> 6.0`. The repository belongs to the account or organisation set by the provider's `owner`. Public visibility is not offered; make a repository public manually only after an explicit review.

## Inputs

| Name | Type | Default | Description |
|---|---|---|---|
| `project` | `string` | n/a | Short project identifier recorded in topics. |
| `environment` | `string` | `"dev"` | One of `dev`, `staging`, `prod`. |
| `name_prefix` | `string` | n/a | Short prefix used to derive the repository name. |
| `repo_name` | `string` | `null` | Explicit repository name; null derives `<name_prefix>-<environment>`. |
| `description` | `string` | `"Managed by Terraform"` | Repository description (max 350 characters). |
| `visibility` | `string` | `"private"` | One of `private`, `internal`. |
| `has_issues` | `bool` | `true` | Enable the issue tracker. |
| `topics` | `list(string)` | `[]` | Extra topics added to the standard ones. |
| `vulnerability_alerts` | `bool` | `true` | Enable Dependabot vulnerability alerts. |
| `gitignore_template` | `string` | `null` | Optional `.gitignore` template for the initial commit. |

## Outputs

| Name | Description |
|---|---|
| `repository_name` | Name of the repository. |
| `repository_full_name` | `owner/repository` string. |
| `repository_html_url` | HTTPS URL of the repository. |
| `default_branch` | Default branch of the repository. |
| `vulnerability_alerts_enabled` | Whether Dependabot alerts were enabled. |

## Usage

```hcl
module "repository" {
  source = "./modules/repository"

  project     = "acme"
  environment = "prod"
  name_prefix = "acme-payments"

  description       = "Payments API infrastructure and application"
  gitignore_template = "Terraform"
}
```

`auto_init = true` gives the repository an initial commit so branch protection can be applied to the default branch straight away. Deleting a repository via `terraform destroy` is irreversible; set `lifecycle { prevent_destroy = true }` on the module call for repositories that must outlive a stack.

## Cost and cleanup

Free on GitHub Free for private repositories; organisation rules such as code owners and protected branches may require a paid plan. `terraform destroy` deletes the repository with all issues, code and history.

## Example

Runnable example: [examples/basic](examples/basic/README.md)
