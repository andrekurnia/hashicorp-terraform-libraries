output "namespace_name" {
  description = "Namespace that holds the identity."
  value       = module.namespace.namespace_name
}

output "service_account_name" {
  description = "Name of the created ServiceAccount."
  value       = module.rbac.service_account_name
}

output "role_name" {
  description = "Name of the namespaced Role."
  value       = module.rbac.role_name
}

output "role_binding_name" {
  description = "Name of the RoleBinding."
  value       = module.rbac.role_binding_name
}
