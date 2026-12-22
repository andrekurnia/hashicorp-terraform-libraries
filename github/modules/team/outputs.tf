output "team_id" {
  description = "Numeric identifier of the team."
  value       = github_team.this.id
}

output "team_name" {
  description = "Display name of the team."
  value       = github_team.this.name
}

output "team_slug" {
  description = "URL slug of the team."
  value       = github_team.this.slug
}

output "member_count" {
  description = "Number of managed team memberships."
  value       = length(var.members)
}
