output "tags" {
  description = "Merged standard tag map."
  value       = module.standard_tags.tags
}

output "name_prefix" {
  description = "Derived <name_prefix>-<environment> string."
  value       = module.standard_tags.name_prefix
}

output "label" {
  description = "Final label object stored in terraform_data.label."
  value       = terraform_data.label.output
}
