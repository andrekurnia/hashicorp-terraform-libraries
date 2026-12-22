output "datasource_uid" {
  description = "Grafana UID of the data source, used by dashboards and alert rules."
  value       = grafana_data_source.this.uid
}

output "datasource_name" {
  description = "Display name of the data source."
  value       = grafana_data_source.this.name
}

output "datasource_type" {
  description = "Grafana type identifier of the data source."
  value       = grafana_data_source.this.type
}

output "datasource_url" {
  description = "URL configured on the data source."
  value       = grafana_data_source.this.url
}
