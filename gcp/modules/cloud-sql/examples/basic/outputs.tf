output "network_name" {
  description = "Name of the VPC the database range is peered to."
  value       = module.vpc_network.network_name
}

output "instance_name" {
  description = "Name of the Cloud SQL instance."
  value       = module.cloud_sql.instance_name
}

output "instance_self_link" {
  description = "Self link of the Cloud SQL instance."
  value       = module.cloud_sql.instance_self_link
}

output "connection_name" {
  description = "Connection name for Cloud SQL connectors."
  value       = module.cloud_sql.connection_name
}

output "private_ip_address" {
  description = "Private IP address of the instance."
  value       = module.cloud_sql.private_ip_address
}

output "database_name" {
  description = "Name of the application database."
  value       = module.cloud_sql.database_name
}
