# aws/github-oidc-role

IAM role that GitHub Actions assumes through OpenID Connect, with no long-lived AWS access keys.

## What it creates

| Resource | Purpose |
|---|---|
| `aws_iam_openid_connect_provider` | GitHub Actions OIDC provider `token.actions.githubusercontent.com` (optional, one per account). |
| `aws_iam_role` | Role `<name_prefix>-<environment>-<role_suffix>` whose trust policy only federates GitHub and only for the listed repository subjects. |
| `aws_iam_role_policy_attachment` | Managed policies attached to the role. |
| `aws_iam_role_policy` | Inline policies attached to the role. |

Minimum provider version: `hashicorp/aws ~> 6.0`. The trust policy requires `aud = sts.amazonaws.com` and restricts `sub` with `StringLike` to `repo:<owner>/<name>:ref:refs/heads/<branch>`, `repo:<owner>/<name>:environment:<env>` and optionally `repo:<owner>/<name>:pull_request`. Look-alike repositories or tags cannot assume the role because the `sub` claim is matched exactly apart from the wildcard the GitHub claim itself allows.

## Inputs

| Name | Type | Default | Description |
|---|---|---|---|
| `project` | `string` | n/a | Short project identifier applied to every tag. |
| `environment` | `string` | n/a | One of `dev`, `staging`, `prod`. |
| `name_prefix` | `string` | n/a | Prefix for the derived role name. |
| `role_suffix` | `string` | `"deploy"` | Suffix distinguishing roles sharing one prefix. |
| `create_oidc_provider` | `bool` | `true` | Create the GitHub OIDC provider in this account. |
| `oidc_provider_arn` | `string` | `null` | Existing provider ARN when `create_oidc_provider = false`. |
| `github_repository` | `string` | n/a | `owner/name` of the allowed repository. |
| `allowed_branches` | `list(string)` | `["main"]` | Branches allowed to assume the role. |
| `allowed_environments` | `list(string)` | `[]` | GitHub deployment environments allowed to assume the role. |
| `allowed_pull_request` | `bool` | `false` | Allow `pull_request` runs to assume the role. |
| `policy_arns` | `list(string)` | `[]` | Managed policies to attach. |
| `inline_policies` | `map(string)` | `{}` | Inline policy name to JSON document. |
| `max_session_duration` | `number` | `3600` | Maximum session duration in seconds (3600-43200). |
| `tags` | `map(string)` | `{}` | Extra tags; override standard keys. |

## Outputs

| Name | Description |
|---|---|
| `role_arn` | ARN of the role GitHub Actions assumes. |
| `role_name` | Name of the role. |
| `oidc_provider_arn` | ARN of the OIDC provider in use. |
| `allowed_subjects` | Subject claims permitted by the trust policy. |

## Usage

```hcl
module "github_deploy" {
  source = "./modules/github-oidc-role"

  project           = "payments"
  environment       = "prod"
  name_prefix       = "acme-payments"
  github_repository = "acme/payments-infra"
  allowed_branches  = ["main"]
  policy_arns       = [aws_iam_policy.deploy.arn]
}
```

In the workflow, request the short-lived token with the standard action:

```yaml
permissions:
  id-token: write
  contents: read
steps:
  - uses: aws-actions/configure-aws-credentials@v4
    with:
      role-to-assume: ${{ vars.AWS_DEPLOY_ROLE_ARN }}
      aws-region: us-east-1
```

One OIDC provider per account is enough. Create it with the first stack (`create_oidc_provider = true`) and pass its ARN to the others.

## Cost and cleanup

No charge for the IAM role or OIDC provider. Remove the role and policy attachments with `terraform destroy`; if the module created the provider and other stacks use it, set `create_oidc_provider = false` first or the delete fails because the provider is in use.

## Example

Runnable example: [examples/basic](examples/basic/README.md)
