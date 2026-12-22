# github

Reusable Terraform modules, runnable examples and a provider guide for GitHub organisation and repository governance (`integrations/github ~> 6.0`).

## What it manages

| Area | Modules |
|---|---|
| Repositories | Hardened repositories: private by default, squash-only merges, branch deletion on merge, wiki and projects off, standard topics, Dependabot alerts. |
| Branch protection | Protection rules on a branch: admins enforced, no force pushes, no deletions, linear history, reviews, status checks. |
| Teams | Teams with managed memberships and bounded repository permissions. |

The `examples/repo-hardening` root composes all three modules for one guarded repository and its developers team.

Provider version note: this pack pins `~> 6.0` (v6 renamed several attributes and moved to `integration/github` style schema for some resources; repository settings such as security features change between minors). Newer majors may exist; upgrade with `terraform init -upgrade` and re-run `terraform validate` on every root. Dependabot alerts use the dedicated `github_repository_vulnerability_alerts` resource, which matches the v6 schema.

## Authentication

The provider reads credentials from the environment; never put a token in `provider` blocks or `.tfvars` files.

- **Local development:** `export GITHUB_TOKEN="<fine-grained or classic PAT>"`. For a personal repository the token needs `repo`; for an organisation team add `admin:org`.
- **CI / GitHub Actions:** use the built-in `GITHUB_TOKEN` for repository-scoped steps, or a GitHub App installation token (short-lived, one hour) for organisation-wide work. Create installation tokens with `actions/create-github-app-token` and mask them in logs.
- **Least privilege:** fine-grained tokens scoped to the single repository need `Administration: read and write`, `Contents: read and write` (for `auto_init`), `Issues: read and write` when `has_issues = true` and the branch protection permission for protection rules. Organisation team management needs the organisation `Administration` permission or a GitHub App with `Organization: Administration`.
- **Never use a personal PAT with full `admin:org` scope in a long-lived pipeline.** Prefer a GitHub App installation token, which expires automatically.

## Owner, naming and naming conventions

- The provider block sets `owner` to the user or organisation (`provider "github" { owner = var.github_owner }`); modules never create provider blocks.
- Repository name defaults to `<name_prefix>-<environment>`; pass `repo_name` to override. Team name is `<name_prefix>-<environment>-<team_suffix>` (default suffix `developers`).
- Repositories always receive topics `managed-by-terraform`, `project-<project>` and `environment-<environment>`, plus `topics`.
- Branch protection is bound to `repository` and `branch` (default `main`) because those are the natural resource keys; it has no `name_prefix`.
- The `team` module deliberately rejects `admin` repository permission; grant admin individually or through an owners team.

## Modules

| Module | Purpose | README |
|---|---|---|
| `repository` | Private-by-default repository with squash-only merges, topics and Dependabot alerts. | [modules/repository](modules/repository/README.md) |
| `branch-protection` | Protected branch with enforced admins, reviews and optional status checks. | [modules/branch-protection](modules/branch-protection/README.md) |
| `team` | Team with member and repository-permission maps. | [modules/team](modules/team/README.md) |

## Examples

| Example | Focus | README |
|---|---|---|
| `repository` basic | One hardened private repository. | [modules/repository/examples/basic](modules/repository/examples/basic/README.md) |
| `branch-protection` basic | Protect `main` on an existing repository. | [modules/branch-protection/examples/basic](modules/branch-protection/examples/basic/README.md) |
| `team` basic | One team with one member. | [modules/team/examples/basic](modules/team/examples/basic/README.md) |
| `repo-hardening` | Repository + branch protection + team in one root. | [examples/repo-hardening](examples/repo-hardening/README.md) |

## Before you apply

- [ ] `GITHUB_TOKEN` is exported and belongs to the right `owner`; `gh api user --jq .login` (or `gh api orgs/<owner>`) succeeds with it.
- [ ] The token has the scopes each module needs (`repo`, `admin:org` for teams) and you accept that a PAT in a shell history is a secret; prefer a GitHub App token.
- [ ] Organisation policy allows the chosen visibility (`private` or `internal` is a GitHub Enterprise feature) and squash-only merges.
- [ ] Usernames in `members` and `member_username` already belong to the organisation; otherwise the apply fails or sends an invitation that must be accepted out of band.
- [ ] Branch protection on private repositories needs GitHub Pro, Team or Enterprise; the status check `ci / validate` should exist as a workflow job before requiring it.
- [ ] Remote state configured; see [backend.tf.example](backend.tf.example).
- [ ] Destroying a repository deletes its code, issues and settings irreversibly. Add `lifecycle { prevent_destroy = true }` to module calls for long-lived repositories.

## Backend template

Copy [backend.tf.example](backend.tf.example) into a root and replace the placeholders with your state bucket. Any state backend works; see [terraform-core/backend.tf.example](../terraform-core/backend.tf.example).

## Troubleshooting

| Symptom | Cause | Fix |
|---|---|---|
| `401 Bad credentials` | `GITHUB_TOKEN` missing, expired or a revoked PAT. | Export a fresh token; confirm with `gh auth status` or an API call. |
| `403 Resource not accessible by integration` | Token or GitHub App lacks the scope or permission. | Add repository `Administration: write` (or `repo` scope) and `admin:org` for teams; for App tokens grant the same permissions on the installation. |
| `404 Not Found` on the organisation, team or repository | `owner` typo, or token user is not a member of the organisation. | Check `github_owner`, organisation membership and SSO authorisation for the PAT. |
| `Branch not found` when creating protection | Repository has no commits yet. | Create the repository with `auto_init = true` (repository module default) or push an initial commit before applying branch protection. |
| `422 Validation Failed` on topics | Topic contains uppercase, spaces or more than 50 characters. | Use lowercase letters, digits and hyphens only. |
| `Name has already been taken` for a team | Team names are unique across the organisation. | Pick another `name_prefix` or `team_suffix`. |
| Repository visibility shows `public` after apply | Repository existed before and was public; Terraform only changes the attribute it manages in state. | Import the repository first or set visibility explicitly in the module and review the plan. |
| `required_status_checks` never satisfies | Check context does not match the CI job name. | Use the exact job display name, for example `ci / validate`, and note it is case-insensitive. |

## Extending

- Add modules by copying an existing layout (`main.tf`, `variables.tf`, `outputs.tf`, `versions.tf`, `README.md`, `examples/basic/`). Keep the standard `project`, `environment`, `name_prefix` inputs for anything that creates a named object.
- Compose new stacks in `examples/` using `../../modules/<name>` sources, as [repo-hardening](examples/repo-hardening/README.md) does.
- To manage many repositories with one definition use `for_each` over a map of repository configs at the root, as shown in [use-cases/mid/M1.12-for-each-many-of-a-kind.md](../use-cases/mid/M1.12-for-each-many-of-a-kind.md).
- Related guides: [terraform-core](../terraform-core/README.md) and the use cases in [use-cases/](../use-cases/README.md).
