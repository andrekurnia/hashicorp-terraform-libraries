output "repository_name" {
  description = "Name of the GitHub repository."
  value       = github_repository.this.name
}

output "repository_full_name" {
  description = "Owner and repository name, for example example-org/acme-demo-dev."
  value       = github_repository.this.full_name
}

output "repository_html_url" {
  description = "HTTPS URL of the repository."
  value       = github_repository.this.html_url
}

output "default_branch" {
  description = "Default branch of the repository."
  value       = github_repository.this.default_branch
}

output "vulnerability_alerts_enabled" {
  description = "Whether Dependabot vulnerability alerts were enabled."
  value       = var.vulnerability_alerts
}
