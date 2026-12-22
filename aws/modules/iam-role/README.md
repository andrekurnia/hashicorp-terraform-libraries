# aws/iam-role

Least-privilege IAM role factory: one role, a service trust policy, and only the managed and inline policies you pass in.

## What it creates

| Resource | Purpose |
|---|---|
| `aws_iam_role` | Role named `<name_prefix>-<environment>-<role_suffix>` with a trust policy for `trusted_service_principals`. |
| `aws_iam_role_policy_attachment` | One attachment per ARN in `managed_policy_arns` (none by default). |
| `aws_iam_role_policy` | One inline policy per entry in `inline_policies` for resource-scoped permissions. |
| `aws_iam_instance_profile` | Optional EC2 instance profile when `create_instance_profile = true`. |

Minimum provider version: `hashicorp/aws ~> 6.0`.

## Inputs

| Name | Type | Default | Description |
|---|---|---|---|
| `project` | `string` | n/a | Short project identifier applied to every tag. |
| `environment` | `string` | n/a | One of `dev`, `staging`, `prod`. |
| `name_prefix` | `string` | n/a | Prefix for the derived role name. |
| `role_suffix` | `string` | `"app"` | Distinguishes roles sharing one prefix. |
| `role_description` | `string` | `"IAM role managed by Terraform."` | Description stored on the role. |
| `trusted_service_principals` | `list(string)` | n/a | Services allowed to assume the role. |
| `managed_policy_arns` | `list(string)` | `[]` | Managed policy ARNs to attach. |
| `inline_policies` | `map(string)` | `{}` | Inline policy name to JSON document. |
| `permissions_boundary_arn` | `string` | `null` | Optional permissions boundary. |
| `max_session_duration` | `number` | `3600` | Session duration in seconds (3600-43200). |
| `path` | `string` | `"/"` | IAM path. |
| `create_instance_profile` | `bool` | `false` | Also create an EC2 instance profile. |
| `tags` | `map(string)` | `{}` | Extra tags; override standard keys. |

## Outputs

| Name | Description |
|---|---|
| `role_name` | Name of the IAM role. |
| `role_arn` | ARN of the IAM role. |
| `role_id` | Stable unique ID of the IAM role. |
| `instance_profile_name` | Instance profile name, or `null`. |

## Usage

```hcl
data "aws_iam_policy_document" "read_bucket" {
  statement {
    effect    = "Allow"
    actions   = ["s3:GetObject"]
    resources = ["${module.s3_bucket.bucket_arn}/*"]
  }
}

module "iam_role" {
  source = "./modules/iam-role"

  project                    = "payments"
  environment                = "prod"
  name_prefix                = "acme-payments"
  role_suffix                = "reader"
  trusted_service_principals = ["ec2.amazonaws.com"]
  create_instance_profile    = true

  inline_policies = {
    read-bucket = data.aws_iam_policy_document.read_bucket.json
  }
}
```

## Cost and cleanup

IAM roles, policies and instance profiles are free. `terraform destroy` removes the role only after inline policies and attachments created by this module; roles attached to running EC2 instances fail to delete until the instance is replaced or terminated.

## Example

Runnable example: [examples/basic](examples/basic/README.md)
