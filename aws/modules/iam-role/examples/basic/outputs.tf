output "role_name" {
  description = "Name of the IAM role."
  value       = module.iam_role.role_name
}

output "role_arn" {
  description = "ARN of the IAM role."
  value       = module.iam_role.role_arn
}

output "role_id" {
  description = "Stable unique ID of the IAM role."
  value       = module.iam_role.role_id
}

output "instance_profile_name" {
  description = "Name of the EC2 instance profile."
  value       = module.iam_role.instance_profile_name
}
