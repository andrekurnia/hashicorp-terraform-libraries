output "repository_full_name" {
  description = "Owner and repository name."
  value       = module.repository.repository_full_name
}

output "repository_html_url" {
  description = "HTTPS URL of the repository."
  value       = module.repository.repository_html_url
}

output "default_branch" {
  description = "Default branch of the repository."
  value       = module.repository.default_branch
}

output "branch_pattern" {
  description = "Protected branch name."
  value       = module.branch_protection.branch_pattern
}

output "enforce_admins" {
  description = "Whether administrators are subject to the branch rules."
  value       = module.branch_protection.enforce_admins
}

output "team_name" {
  description = "Display name of the developers team."
  value       = module.team.team_name
}

output "team_slug" {
  description = "URL slug of the developers team."
  value       = module.team.team_slug
}
