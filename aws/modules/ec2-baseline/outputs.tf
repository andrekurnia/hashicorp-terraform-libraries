output "instance_id" {
  description = "ID of the EC2 instance."
  value       = aws_instance.this.id
}

output "private_ip" {
  description = "Private IPv4 address of the instance."
  value       = aws_instance.this.private_ip
}

output "security_group_id" {
  description = "ID of the instance security group."
  value       = aws_security_group.this.id
}

output "iam_role_arn" {
  description = "ARN of the generated SSM role, or null when enable_ssm is false."
  value       = try(module.ssm_role[0].role_arn, null)
}
