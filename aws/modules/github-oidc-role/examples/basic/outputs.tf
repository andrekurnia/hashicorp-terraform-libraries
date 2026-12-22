output "role_arn" {
  description = "ARN of the role GitHub Actions assumes."
  value       = module.github_oidc_role.role_arn
}

output "role_name" {
  description = "Name of the role."
  value       = module.github_oidc_role.role_name
}

output "oidc_provider_arn" {
  description = "ARN of the GitHub Actions OIDC provider."
  value       = module.github_oidc_role.oidc_provider_arn
}

output "allowed_subjects" {
  description = "OIDC subject claims allowed to assume the role."
  value       = module.github_oidc_role.allowed_subjects
}
