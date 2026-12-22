output "db_instance_id" {
  description = "Identifier of the RDS instance."
  value       = module.rds_postgres.db_instance_id
}

output "db_instance_arn" {
  description = "ARN of the RDS instance."
  value       = module.rds_postgres.db_instance_arn
}

output "db_endpoint" {
  description = "Connection endpoint in host:port form."
  value       = module.rds_postgres.db_endpoint
}

output "db_port" {
  description = "Port the database listens on."
  value       = module.rds_postgres.db_port
}

output "master_user_secret_arn" {
  description = "ARN of the Secrets Manager secret holding the master password."
  value       = module.rds_postgres.master_user_secret_arn
}
