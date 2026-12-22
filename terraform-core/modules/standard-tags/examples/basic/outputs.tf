output "tags" {
  description = "Merged standard tag map produced by the module."
  value       = module.standard_tags.tags
}

output "name_prefix" {
  description = "Derived name prefix produced by the module."
  value       = module.standard_tags.name_prefix
}
