output "namespace_name" {
  description = "Namespace that holds the workload."
  value       = module.namespace.namespace_name
}

output "deployment_name" {
  description = "Name of the created Deployment."
  value       = module.workload.deployment_name
}

output "service_name" {
  description = "Name of the created Service."
  value       = module.workload.service_name
}

output "service_port" {
  description = "Port exposed by the Service."
  value       = module.workload.service_port
}
