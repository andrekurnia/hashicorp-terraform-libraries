# aws

Reusable Terraform modules, runnable examples and a provider guide for Amazon Web Services (`hashicorp/aws ~> 6.0`).

## What it manages

| Area | Modules |
|---|---|
| Storage | Hardened S3 buckets, remote state bucket and DynamoDB lock table. |
| Identity | Least-privilege IAM roles and GitHub Actions OIDC federation without access keys. |
| Network | Two-tier VPC with public/private subnets, NAT, route tables and flow logs; security groups whose ingress/egress rules are keyed maps with one target each. |
| Edge | Application Load Balancer with target group, HTTP listener and optional HTTPS listener with 301 redirect. |
| Compute | Hardened EC2 instances with IMDSv2, encrypted volumes and SSM Session Manager. |
| Data | Private, encrypted RDS for PostgreSQL with a managed master password. |

The `examples/web-app-stack` root composes the network, edge, compute and data modules into a three-tier stack: ALB in the public subnets, web instance accepting the app port only from the ALB security group, private PostgreSQL behind it.

Provider version note: this pack pins `~> 6.0` (6.x is current at the time of writing). AWS provider majors ship roughly every quarter with breaking changes; read the upstream upgrade guide before widening the constraint.

## Authentication

Never put access keys in `terraform.tfvars` or CI variables. Pick one of these short-lived credential sources:

- **Local development:** AWS IAM Identity Center (SSO) via `aws sso login --profile <profile>` and `export AWS_PROFILE=<profile>`; the provider picks up refreshed credentials automatically.
- **CI / GitHub Actions:** OIDC federation using the [github-oidc-role](modules/github-oidc-role/README.md) module with `aws-actions/configure-aws-credentials`. The workflow needs `permissions: id-token: write` and a role ARN; no static keys exist.
- **Cross-account automation:** assume a role with `assume_role { role_arn = ... }` or profiles in `~/.aws/config`. Use external IDs for third parties.

Create one OIDC provider per account, then pass its ARN into further stacks with `create_oidc_provider = false`.

## Region and naming conventions

- Set the region once per root via the provider block (`var.aws_region`, default `us-east-1`). Modules never hardcode a region.
- Every resource name derives from `name_prefix`, typically `<org>-<app>` plus the `environment` (`dev`, `staging`, `prod`). No hardcoded account names.
- Standard tags come from each module: `project`, `environment`, `managed_by = "terraform"`. Pass `tags` to add or override keys.
- Global resources: S3 bucket names (state bucket), IAM role names and OIDC providers are account- or world-unique; include an organisation hint in `name_prefix`.
- AMIs are region-specific. Resolve them in the root (SSM public parameter `/aws/service/ami-amazon-linux-latest/al2023-ami-kernel-default-x86_64` or a `data "aws_ami"` block) and pass `ami_id` to the module.

## Modules

| Module | Purpose | README |
|---|---|---|
| `s3-bucket` | Private, versioned, encrypted bucket with TLS-only policy and lifecycle housekeeping. | [modules/s3-bucket](modules/s3-bucket/README.md) |
| `iam-role` | IAM role with trust policy, managed and inline policies, optional instance profile. | [modules/iam-role](modules/iam-role/README.md) |
| `vpc` | VPC with public/private subnets across 1-4 AZs, NAT gateway(s), route tables, flow logs. | [modules/vpc](modules/vpc/README.md) |
| `security-group` | Security group whose ingress/egress rules are keyed map entries (CIDR or referenced group), no ingress by default. | [modules/security-group](modules/security-group/README.md) |
| `alb` | Application Load Balancer, target group, HTTP listener, optional HTTPS listener (443) with HTTP 301 redirect. | [modules/alb](modules/alb/README.md) |
| `ec2-baseline` | Hardened EC2 instance: IMDSv2, encrypted root, no public IP, SSM role, keyed ingress rules. | [modules/ec2-baseline](modules/ec2-baseline/README.md) |
| `rds-postgres` | Private encrypted PostgreSQL with managed master password in Secrets Manager. | [modules/rds-postgres](modules/rds-postgres/README.md) |
| `state-backend` | Bootstrap S3 state bucket plus DynamoDB lock table. | [modules/state-backend](modules/state-backend/README.md) |
| `github-oidc-role` | GitHub Actions OIDC provider and repository-scoped deploy role. | [modules/github-oidc-role](modules/github-oidc-role/README.md) |

## Examples

| Example | Focus | README |
|---|---|---|
| `s3-bucket` basic | Bucket in the current account with default hardening. | [modules/s3-bucket/examples/basic](modules/s3-bucket/examples/basic/README.md) |
| `iam-role` basic | Reader role with one inline policy and instance profile. | [modules/iam-role/examples/basic](modules/iam-role/examples/basic/README.md) |
| `vpc` basic | Two-AZ VPC in `10.10.0.0/16` with flow logs. | [modules/vpc/examples/basic](modules/vpc/examples/basic/README.md) |
| `security-group` basic | Keyed ingress/egress rules on a group in the default VPC. | [modules/security-group/examples/basic](modules/security-group/examples/basic/README.md) |
| `alb` basic | Internal ALB with target group and HTTP listener behind a generated security group. | [modules/alb/examples/basic](modules/alb/examples/basic/README.md) |
| `ec2-baseline` basic | One Amazon Linux 2023 instance in the default VPC via SSM. | [modules/ec2-baseline/examples/basic](modules/ec2-baseline/examples/basic/README.md) |
| `rds-postgres` basic | PostgreSQL in the default VPC with Secrets Manager password. | [modules/rds-postgres/examples/basic](modules/rds-postgres/examples/basic/README.md) |
| `state-backend` basic | State bucket and lock table for one environment. | [modules/state-backend/examples/basic](modules/state-backend/examples/basic/README.md) |
| `github-oidc-role` basic | OIDC provider plus deploy role for one repository. | [modules/github-oidc-role/examples/basic](modules/github-oidc-role/examples/basic/README.md) |
| `web-app-stack` | VPC + ALB + web instance + PostgreSQL three-tier stack, internal HTTP by default or internet-facing HTTPS with a certificate. | [examples/web-app-stack](examples/web-app-stack/README.md) |

## Before you apply

- [ ] Credentials are short-lived (`AWS_PROFILE` from SSO, or OIDC in CI) and target the intended account: run `aws sts get-caller-identity`.
- [ ] Region in `terraform.tfvars` matches the region of your AMIs and any existing resources.
- [ ] `name_prefix` is unique enough for global names (S3 buckets, IAM roles).
- [ ] `ami_id` resolves to an existing AMI in the target region.
- [ ] State backend is configured for anything shared; see the repository [backend.tf.example](backend.tf.example) and the [state-backend module](modules/state-backend/README.md).
- [ ] You accept cost and cleanup: NAT gateways, RDS instances and EC2 instances bill hourly. Deletion protection on RDS and DynamoDB must be disabled before destroy.

## Backend template

Copy [backend.tf.example](backend.tf.example) into a root and replace the placeholders with the outputs of the `state-backend` module.

## Troubleshooting

| Symptom | Cause | Fix |
|---|---|---|
| `BucketAlreadyExists` / `BucketAlreadyOwnedByYou` | S3 bucket names are globally unique. | Change `name_prefix` (for example add a company hint). |
| `InvalidAMIID.NotFound` | AMI does not exist in the configured region. | Resolve the AMI for that region or change `aws_region`. |
| `EntityAlreadyExists: ... oidc-provider` | The account already has the GitHub OIDC provider. | Set `create_oidc_provider = false` and pass `oidc_provider_arn`. |
| `InvalidParameterCombination` or `InvalidDBInstanceState` on destroy | RDS deletion protection is enabled. | Apply with `deletion_protection = false` (or `db_deletion_protection = false`), then destroy. |
| `DependencyViolation` deleting a security group | Another security group references it (for example the DB group trusts the web group). | Destroy in the right order: Terraform handles it inside one root; across roots remove the referencing rule first. |
| `AuthFailure` / `ExpiredToken` | SSO session expired. | `aws sso login --profile <profile>` again. |
| `Error: failed to get shared config profile` | `AWS_PROFILE` not exported in this shell. | Export it, or pass `--profile` to the AWS CLI when debugging. |
| Flow logs missing | IAM role creation lag after apply. | Wait a minute and check `aws ec2 describe-flow-logs`. |

## Extending

- Add a module by copying the layout of an existing one (`main.tf`, `variables.tf`, `outputs.tf`, `versions.tf`, `README.md`, `examples/basic/`) and keep the same tagging, naming and validation conventions.
- Add `tests/<name>.tftest.hcl` with `mock_provider "aws" {}` for plan-time behaviour and variable validation; `terraform test` runs them without credentials (see `modules/alb/tests/` for an example).
- Compose new stacks in `examples/` using `../../modules/<name>` sources, as [web-app-stack](examples/web-app-stack/README.md) does.
- Keep provider constraints on `~> 6.0` until you deliberately upgrade; then run `terraform init -upgrade` and `terraform validate` on every root.
- Related guides: [terraform-core](../terraform-core/README.md) for state, module design and CI patterns, and the use cases in [use-cases/](../use-cases/README.md).
