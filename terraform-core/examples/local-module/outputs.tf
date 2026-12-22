output "tags" {
  description = "Merged standard tag map."
  value       = module.standard_tags.tags
}

output "name_prefix" {
  description = "Derived <name_prefix>-<environment> string."
  value       = module.standard_tags.name_prefix
}

output "service_names" {
  description = "Per-service names produced by the for_each over local.services."
  value       = { for name, resource in terraform_data.service : name => resource.output.name }
}
