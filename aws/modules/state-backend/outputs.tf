output "state_bucket_id" {
  description = "Name of the S3 bucket that stores Terraform state."
  value       = module.state_bucket.bucket_id
}

output "state_bucket_arn" {
  description = "ARN of the S3 bucket that stores Terraform state."
  value       = module.state_bucket.bucket_arn
}

output "lock_table_name" {
  description = "Name of the DynamoDB table used for state locking."
  value       = aws_dynamodb_table.lock.name
}

output "lock_table_arn" {
  description = "ARN of the DynamoDB table used for state locking."
  value       = aws_dynamodb_table.lock.arn
}
