output "datasource_uid" {
  description = "UID of the registered Prometheus data source."
  value       = module.data_source.datasource_uid
}

output "folder_uid" {
  description = "UID of the dashboards folder."
  value       = module.dashboards.folder_uid
}

output "folder_title" {
  description = "Title of the dashboards folder."
  value       = module.dashboards.folder_title
}

output "dashboard_uids" {
  description = "Map of dashboard key to dashboard UID."
  value       = module.dashboards.dashboard_uids
}

output "contact_point_name" {
  description = "Name of the email contact point."
  value       = module.alerting.contact_point_name
}

output "rule_group_name" {
  description = "Name of the alert rule group."
  value       = module.alerting.rule_group_name
}
