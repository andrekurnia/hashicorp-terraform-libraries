output "team_id" {
  description = "Numeric identifier of the team."
  value       = module.team.team_id
}

output "team_name" {
  description = "Display name of the team."
  value       = module.team.team_name
}

output "team_slug" {
  description = "URL slug of the team."
  value       = module.team.team_slug
}

output "member_count" {
  description = "Number of managed team memberships."
  value       = module.team.member_count
}
