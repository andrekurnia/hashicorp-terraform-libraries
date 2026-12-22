locals {
  lock_table_name = "${var.name_prefix}-${var.environment}-${var.lock_table_suffix}"

  tags = merge(
    {
      project     = var.project
      environment = var.environment
      managed_by  = "terraform"
    },
    var.tags,
  )
}

module "state_bucket" {
  source = "../s3-bucket"

  project                          = var.project
  environment                      = var.environment
  name_prefix                      = var.name_prefix
  bucket_suffix                    = var.bucket_suffix
  versioning_enabled               = true
  kms_key_arn                      = var.kms_key_arn
  lifecycle_expire_noncurrent_days = var.lifecycle_expire_noncurrent_days
  force_destroy                    = false
  tags                             = var.tags
}

resource "aws_dynamodb_table" "lock" {
  name                        = local.lock_table_name
  billing_mode                = "PAY_PER_REQUEST"
  hash_key                    = "LockID"
  deletion_protection_enabled = true

  attribute {
    name = "LockID"
    type = "S"
  }

  point_in_time_recovery {
    enabled = true
  }

  server_side_encryption {
    enabled     = true
    kms_key_arn = var.kms_key_arn
  }

  tags = merge(local.tags, { Name = local.lock_table_name })
}
