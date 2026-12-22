output "folder_uid" {
  description = "UID of the Grafana folder."
  value       = grafana_folder.this.uid
}

output "folder_title" {
  description = "Title of the Grafana folder."
  value       = grafana_folder.this.title
}

output "dashboard_uids" {
  description = "Map of dashboard key to Grafana dashboard UID."
  value       = { for key, dashboard in grafana_dashboard.this : key => dashboard.uid }
}
