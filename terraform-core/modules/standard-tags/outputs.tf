output "tags" {
  description = "Merged tag map containing project, environment and managed_by, plus optional owner, cost_center and extra_tags."
  value       = local.tags
}

output "name_prefix" {
  description = "Derived lowercase name in the form <name_prefix>-<environment>."
  value       = local.derived_name
}
