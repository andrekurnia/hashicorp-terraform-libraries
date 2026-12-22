output "role_arn" {
  description = "ARN of the IAM role GitHub Actions assumes via OIDC."
  value       = aws_iam_role.this.arn
}

output "role_name" {
  description = "Name of the IAM role."
  value       = aws_iam_role.this.name
}

output "oidc_provider_arn" {
  description = "ARN of the GitHub Actions OIDC provider used by the trust policy."
  value       = local.provider_arn
}

output "allowed_subjects" {
  description = "OIDC subject claims allowed to assume the role."
  value       = local.subjects
}
