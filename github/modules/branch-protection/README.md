# github/branch-protection

Protects a branch (default `main`) on an existing repository: admins enforced, no force pushes, no deletions, linear history, reviews required, optional required status checks.

## What it creates

| Resource | Purpose |
|---|---|
| `github_branch_protection` | Protection rule for `branch` on `repository` with `enforce_admins` (default `true`), `allows_deletions = false`, `allows_force_pushes = false`, `required_linear_history`, review requirements via `required_pull_request_reviews`, and status checks via `required_status_checks` when enabled. |

A `check` block warns at plan time when `require_status_checks = true` but no contexts are listed. Status check names are case-insensitive and must match the job names reported by your CI.

## Inputs

| Name | Type | Default | Description |
|---|---|---|---|
| `repository` | `string` | n/a | Repository name. |
| `branch` | `string` | `"main"` | Branch name or pattern to protect. |
| `enforce_admins` | `bool` | `true` | Apply rules to administrators. |
| `require_pull_request_reviews` | `bool` | `true` | Require PR reviews. |
| `required_approving_review_count` | `number` | `1` | Approvals required (0-6). |
| `dismiss_stale_reviews` | `bool` | `true` | Dismiss approvals on new commits. |
| `require_code_owner_reviews` | `bool` | `false` | Require code owner review. |
| `require_status_checks` | `bool` | `false` | Require status checks. |
| `required_status_checks` | `list(string)` | `[]` | Required check contexts. |
| `required_linear_history` | `bool` | `true` | Disallow merge commits. |
| `require_conversation_resolution` | `bool` | `true` | Require resolved conversations. |
| `require_signed_commits` | `bool` | `false` | Require signed commits. |
| `project` | `string` | `"demo"` | Project identifier used in the check message. |

## Outputs

| Name | Description |
|---|---|
| `branch_protection_id` | Identifier of the protection rule. |
| `branch_pattern` | Protected branch name or pattern. |
| `repository` | Repository name. |
| `enforce_admins` | Whether administrators are covered. |

## Usage

```hcl
module "branch_protection" {
  source = "./modules/branch-protection"

  repository             = module.repository.repository_name
  branch                 = "main"
  required_status_checks = ["ci / terraform-validate"]
  require_status_checks  = true
}
```

Branch protection needs at least one commit on the branch, so create the repository with `auto_init = true` (as the repository module does) or push a commit before applying.

## Cost and cleanup

Protected branches on private repositories require GitHub Pro, Team or Enterprise; on public repositories the feature is free. `terraform destroy` only removes the protection rule; the branch and its commits stay untouched.

## Example

Runnable example: [examples/basic](examples/basic/README.md)
