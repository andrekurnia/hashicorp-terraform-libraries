output "datasource_uid" {
  description = "Grafana UID of the data source."
  value       = module.prometheus.datasource_uid
}

output "datasource_name" {
  description = "Display name of the data source."
  value       = module.prometheus.datasource_name
}

output "datasource_type" {
  description = "Grafana type identifier of the data source."
  value       = module.prometheus.datasource_type
}

output "datasource_url" {
  description = "URL configured on the data source."
  value       = module.prometheus.datasource_url
}
