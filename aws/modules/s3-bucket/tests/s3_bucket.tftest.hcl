mock_provider "aws" {}

variables {
  project     = "demo"
  environment = "dev"
  name_prefix = "acme-demo"
}

run "plan_defaults" {
  command = plan

  assert {
    condition     = aws_s3_bucket.this.bucket == "acme-demo-dev-data"
    error_message = "bucket name must follow <name_prefix>-<environment>-<bucket_suffix>."
  }

  assert {
    condition     = aws_s3_bucket_versioning.this.versioning_configuration[0].status == "Enabled"
    error_message = "versioning must be enabled by default."
  }

  assert {
    condition     = aws_s3_bucket_public_access_block.this.block_public_acls && aws_s3_bucket_public_access_block.this.restrict_public_buckets
    error_message = "all public access blocks must be enabled."
  }

  assert {
    condition     = one([for r in aws_s3_bucket_server_side_encryption_configuration.this.rule : one([for d in r.apply_server_side_encryption_by_default : d.sse_algorithm])]) == "AES256"
    error_message = "SSE-S3 must be used when kms_key_arn is null."
  }

  assert {
    condition     = aws_s3_bucket.this.force_destroy == false
    error_message = "force_destroy must default to false."
  }
}

run "custom_suffix_and_kms" {
  command = plan

  variables {
    bucket_suffix = "logs"
    kms_key_arn   = "arn:aws:kms:us-east-1:000000000000:key/00000000-0000-0000-0000-000000000000"
  }

  assert {
    condition     = aws_s3_bucket.this.bucket == "acme-demo-dev-logs"
    error_message = "bucket_suffix must be appended to the derived bucket name."
  }

  assert {
    condition     = one([for r in aws_s3_bucket_server_side_encryption_configuration.this.rule : one([for d in r.apply_server_side_encryption_by_default : d.sse_algorithm])]) == "aws:kms"
    error_message = "a KMS key ARN must select SSE-KMS."
  }
}

run "rejects_unknown_environment" {
  command = plan

  variables {
    environment = "qa"
  }

  expect_failures = [var.environment]
}

run "rejects_invalid_suffix" {
  command = plan

  variables {
    bucket_suffix = "Bad_Suffix"
  }

  expect_failures = [var.bucket_suffix]
}
