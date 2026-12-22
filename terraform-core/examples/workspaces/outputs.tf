output "environment" {
  description = "Environment selected from the current workspace."
  value       = local.config.environment
}

output "name_prefix" {
  description = "Derived name prefix for the current workspace."
  value       = module.standard_tags.name_prefix
}

output "tags" {
  description = "Merged tag map for the current workspace."
  value       = module.standard_tags.tags
}
