output "instance_id" {
  description = "ID of the EC2 instance."
  value       = module.ec2_baseline.instance_id
}

output "private_ip" {
  description = "Private IPv4 address of the instance."
  value       = module.ec2_baseline.private_ip
}

output "security_group_id" {
  description = "ID of the instance security group."
  value       = module.ec2_baseline.security_group_id
}

output "iam_role_arn" {
  description = "ARN of the generated SSM role."
  value       = module.ec2_baseline.iam_role_arn
}
