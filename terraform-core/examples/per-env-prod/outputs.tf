output "environment" {
  description = "Environment baked into this root module."
  value       = local.environment
}

output "name_prefix" {
  description = "Derived name prefix for the prod environment."
  value       = module.standard_tags.name_prefix
}

output "tags" {
  description = "Merged tag map for the prod environment."
  value       = module.standard_tags.tags
}

output "deployment_id" {
  description = "Terraform-managed deployment identifier (known after apply)."
  value       = terraform_data.deployment.id
}
