# aws/state-backend

Bootstrap bucket and lock table for remote Terraform state: a hardened, versioned, encrypted S3 bucket plus a DynamoDB table with deletion protection.

## What it creates

| Resource | Purpose |
|---|---|
| `module.state_bucket` (s3-bucket) | Versioned, encrypted, non-public S3 bucket `<name_prefix>-<environment>-<bucket_suffix>` with TLS-only bucket policy. |
| `aws_dynamodb_table` | On-demand lock table `<name_prefix>-<environment>-<lock_table_suffix>` keyed on `LockID`, with point-in-time recovery, encryption and deletion protection. |

Minimum provider version: `hashicorp/aws ~> 6.0`. `use_lockfile = true` in the S3 backend (Terraform 1.10+) can replace DynamoDB locking; this module still creates the table because the pack targets Terraform 1.5+ and DynamoDB locking works on every version.

The bucket name must be globally unique. `name_prefix` alone determines it (there is no random suffix), so include an organisation hint such as `acme-payments`.

## Inputs

| Name | Type | Default | Description |
|---|---|---|---|
| `project` | `string` | n/a | Short project identifier applied to every tag. |
| `environment` | `string` | n/a | One of `dev`, `staging`, `prod`. |
| `name_prefix` | `string` | n/a | Globally unique lowercase prefix for bucket and table names. |
| `bucket_suffix` | `string` | `"tfstate"` | Suffix for the state bucket. |
| `lock_table_suffix` | `string` | `"tfstate-lock"` | Suffix for the lock table. |
| `kms_key_arn` | `string` | `null` | Optional customer-managed KMS key for bucket and table. |
| `lifecycle_expire_noncurrent_days` | `number` | `365` | Days before noncurrent state versions are removed. |
| `tags` | `map(string)` | `{}` | Extra tags; override standard keys. |

## Outputs

| Name | Description |
|---|---|
| `state_bucket_id` | Name of the state bucket. |
| `state_bucket_arn` | ARN of the state bucket. |
| `lock_table_name` | Name of the DynamoDB lock table. |
| `lock_table_arn` | ARN of the DynamoDB lock table. |

## Usage

Apply the module once from a local-state root, then point your other roots at it:

```hcl
terraform {
  backend "s3" {
    bucket         = "acme-payments-prod-tfstate"
    key            = "payments/network/terraform.tfstate"
    region         = "us-east-1"
    dynamodb_table = "acme-payments-prod-tfstate-lock"
    encrypt        = true
  }
}
```

## Cost and cleanup

S3 storage and requests are cents per month for typical state files; DynamoDB on-demand locking costs pennies at most; point-in-time recovery adds a small continuous charge. Keep this bucket for the lifetime of the project. Destroying it requires emptying the bucket (it has `force_destroy = false`) and disabling DynamoDB deletion protection first.

## Example

Runnable example: [examples/basic](examples/basic/README.md)
