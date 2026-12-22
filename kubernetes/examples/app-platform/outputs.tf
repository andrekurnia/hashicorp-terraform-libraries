output "namespace_name" {
  description = "Namespace that holds the platform."
  value       = module.namespace.namespace_name
}

output "service_account_name" {
  description = "Least-privilege ServiceAccount created for the workload."
  value       = module.rbac.service_account_name
}

output "role_name" {
  description = "Namespaced Role granted to the ServiceAccount."
  value       = module.rbac.role_name
}

output "deployment_name" {
  description = "Name of the Deployment."
  value       = module.workload.deployment_name
}

output "service_name" {
  description = "Name of the Service."
  value       = module.workload.service_name
}

output "service_port" {
  description = "Port exposed by the Service."
  value       = module.workload.service_port
}
