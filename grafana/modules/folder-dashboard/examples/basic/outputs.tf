output "folder_uid" {
  description = "UID of the Grafana folder."
  value       = module.dashboards.folder_uid
}

output "folder_title" {
  description = "Title of the Grafana folder."
  value       = module.dashboards.folder_title
}

output "dashboard_uids" {
  description = "Map of dashboard key to Grafana dashboard UID."
  value       = module.dashboards.dashboard_uids
}
