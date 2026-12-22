output "state_bucket_id" {
  description = "Name of the bucket that will store Terraform state."
  value       = module.state_backend.state_bucket_id
}

output "state_bucket_arn" {
  description = "ARN of the state bucket."
  value       = module.state_backend.state_bucket_arn
}

output "lock_table_name" {
  description = "Name of the DynamoDB lock table."
  value       = module.state_backend.lock_table_name
}

output "lock_table_arn" {
  description = "ARN of the DynamoDB lock table."
  value       = module.state_backend.lock_table_arn
}
