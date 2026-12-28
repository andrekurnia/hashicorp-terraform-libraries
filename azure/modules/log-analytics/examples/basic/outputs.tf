output "resource_group_name" {
  description = "Resource group that holds the workspace."
  value       = module.resource_group.resource_group_name
}

output "workspace_id" {
  description = "Azure resource ID of the workspace."
  value       = module.log_analytics.workspace_id
}

output "workspace_name" {
  description = "Name of the Log Analytics workspace."
  value       = module.log_analytics.workspace_name
}

output "workspace_customer_id" {
  description = "Customer (workspace) ID used by agents."
  value       = module.log_analytics.workspace_customer_id
}
