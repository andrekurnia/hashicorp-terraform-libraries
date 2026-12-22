# aws/s3-bucket

Private-by-default S3 bucket with encryption, versioning, public access blocked, a TLS-only bucket policy and lifecycle housekeeping.

## What it creates

| Resource | Purpose |
|---|---|
| `aws_s3_bucket` | Bucket named `<name_prefix>-<environment>-<bucket_suffix>`. |
| `aws_s3_bucket_ownership_controls` | `BucketOwnerEnforced`, so ACLs are disabled and the bucket owner owns every object. |
| `aws_s3_bucket_public_access_block` | All four public-access blocks enabled. |
| `aws_s3_bucket_versioning` | Enabled by default. |
| `aws_s3_bucket_server_side_encryption_configuration` | SSE-S3 by default, SSE-KMS with bucket keys when `kms_key_arn` is set. |
| `aws_s3_bucket_lifecycle_configuration` | Expires noncurrent versions and aborts incomplete multipart uploads. |
| `aws_s3_bucket_policy` | Denies any request where `aws:SecureTransport` is false. |

Minimum provider version: `hashicorp/aws ~> 6.0` (the split `aws_s3_bucket_*` resources are required since AWS provider 4.0).

## Inputs

| Name | Type | Default | Description |
|---|---|---|---|
| `project` | `string` | n/a | Short project identifier applied to every tag. |
| `environment` | `string` | n/a | One of `dev`, `staging`, `prod`. |
| `name_prefix` | `string` | n/a | Lowercase prefix for `<name_prefix>-<environment>-<bucket_suffix>`. |
| `bucket_suffix` | `string` | `"data"` | Suffix so one prefix can own several buckets. |
| `versioning_enabled` | `bool` | `true` | Enable object versioning. |
| `kms_key_arn` | `string` | `null` | Customer-managed KMS key ARN; null selects SSE-S3. |
| `lifecycle_expire_noncurrent_days` | `number` | `90` | Days before noncurrent versions are deleted. |
| `lifecycle_abort_incomplete_days` | `number` | `7` | Days before incomplete multipart uploads are aborted. |
| `force_destroy` | `bool` | `false` | Allow destroy of a non-empty bucket. |
| `tags` | `map(string)` | `{}` | Extra tags; override standard keys. |

## Outputs

| Name | Description |
|---|---|
| `bucket_id` | Name (ID) of the bucket. |
| `bucket_arn` | ARN of the bucket. |
| `bucket_regional_domain_name` | Regional domain name for VPC endpoints and CloudFront origins. |

## Usage

```hcl
module "s3_bucket" {
  source = "./modules/s3-bucket"

  project     = "payments"
  environment = "prod"
  name_prefix = "acme-payments"

  # Optional: use a customer-managed key
  # kms_key_arn = aws_kms_key.data.arn
}
```

## Cost and cleanup

S3 charges per GB stored, per request and for noncurrent versions kept by the lifecycle rule. There is no hourly charge for the bucket itself. `terraform destroy` fails while the bucket contains objects and `force_destroy = false`; empty it first or set `force_destroy = true` for disposable environments only.

## Example

Runnable example: [examples/basic](examples/basic/README.md)
