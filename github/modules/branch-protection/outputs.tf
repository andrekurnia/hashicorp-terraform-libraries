output "branch_protection_id" {
  description = "Identifier of the branch protection rule."
  value       = github_branch_protection.this.id
}

output "branch_pattern" {
  description = "Branch name or pattern that is protected."
  value       = github_branch_protection.this.pattern
}

output "repository" {
  description = "Repository the protection applies to."
  value       = var.repository
}

output "enforce_admins" {
  description = "Whether administrators are subject to the rules."
  value       = var.enforce_admins
}
