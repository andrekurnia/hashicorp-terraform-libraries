output "repository_name" {
  description = "Name of the GitHub repository."
  value       = module.repository.repository_name
}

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

output "vulnerability_alerts_enabled" {
  description = "Whether Dependabot vulnerability alerts were enabled."
  value       = module.repository.vulnerability_alerts_enabled
}
