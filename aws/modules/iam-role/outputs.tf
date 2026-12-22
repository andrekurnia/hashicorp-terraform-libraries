output "role_name" {
  description = "Name of the IAM role."
  value       = aws_iam_role.this.name
}

output "role_arn" {
  description = "ARN of the IAM role."
  value       = aws_iam_role.this.arn
}

output "role_id" {
  description = "Stable unique ID of the IAM role."
  value       = aws_iam_role.this.id
}

output "instance_profile_name" {
  description = "Name of the EC2 instance profile, or null when create_instance_profile is false."
  value       = try(aws_iam_instance_profile.this[0].name, null)
}
