output "branch_protection_id" {
  description = "Identifier of the branch protection rule."
  value       = module.branch_protection.branch_protection_id
}

output "branch_pattern" {
  description = "Protected branch name or pattern."
  value       = module.branch_protection.branch_pattern
}

output "repository" {
  description = "Repository the protection applies to."
  value       = module.branch_protection.repository
}

output "enforce_admins" {
  description = "Whether administrators are subject to the rules."
  value       = module.branch_protection.enforce_admins
}
