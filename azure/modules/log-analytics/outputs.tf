output "workspace_id" {
  description = "Azure resource ID of the Log Analytics workspace."
  value       = azurerm_log_analytics_workspace.this.id
}

output "workspace_name" {
  description = "Name of the Log Analytics workspace."
  value       = azurerm_log_analytics_workspace.this.name
}

output "workspace_customer_id" {
  description = "Customer (workspace) ID used by agents and data sources to identify the workspace."
  value       = azurerm_log_analytics_workspace.this.workspace_id
}
