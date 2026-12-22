# github/team

Team `<name_prefix>-<environment>-<team_suffix>` in the provider's organisation with managed memberships and repository permissions.

## What it creates

| Resource | Purpose |
|---|---|
| `github_team` | Team with `description` and `privacy` (`closed` or `secret`). |
| `github_team_membership` | One membership per entry in `members` (key: GitHub username, value: `member` or `maintainer`). |
| `github_team_repository` | One repository permission per entry in `repositories` (key: repository name, value: `pull`, `triage`, `push` or `maintain`). |

Administrative repository permission is deliberately not offered; grant admin to individuals or a dedicated owners team outside this module. The provider needs organisation owner or team maintainer rights plus a token with the `admin:org` scope.

## Inputs

| Name | Type | Default | Description |
|---|---|---|---|
| `project` | `string` | n/a | Short project identifier used to derive the team name. |
| `environment` | `string` | `"dev"` | One of `dev`, `staging`, `prod`. |
| `name_prefix` | `string` | n/a | Short prefix used to derive the team name. |
| `team_suffix` | `string` | `"developers"` | Suffix appended to the team name. |
| `description` | `string` | `"Managed by Terraform"` | Team description. |
| `privacy` | `string` | `"closed"` | One of `closed`, `secret`. |
| `members` | `map(string)` | `{}` | Username to role (`member` or `maintainer`). |
| `repositories` | `map(string)` | `{}` | Repository name to permission (`pull`, `triage`, `push`, `maintain`). |

## Outputs

| Name | Description |
|---|---|
| `team_id` | Numeric identifier of the team. |
| `team_name` | Display name of the team. |
| `team_slug` | URL slug of the team. |
| `member_count` | Number of managed memberships. |

## Usage

```hcl
module "team" {
  source = "./modules/team"

  project     = "acme"
  environment = "prod"
  name_prefix = "acme-payments"

  members = {
    "octocat"    = "maintainer"
    "example-dev" = "member"
  }

  repositories = {
    "acme-payments-prod" = "push"
  }
}
```

Removing a username from `members` removes the person from the team; it does not remove them from the organisation.

## Cost and cleanup

Free on GitHub Free for public repositories. Teams with repository access, code owners and protected branches on private repositories require GitHub Team or Enterprise. `terraform destroy` deletes the team and its repository grants.

## Example

Runnable example: [examples/basic](examples/basic/README.md)
