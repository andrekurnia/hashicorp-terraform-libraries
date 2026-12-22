output "service_account_name" {
  description = "Name of the created ServiceAccount."
  value       = kubernetes_service_account_v1.this.metadata[0].name
}

output "role_name" {
  description = "Name of the namespaced Role."
  value       = kubernetes_role_v1.this.metadata[0].name
}

output "role_binding_name" {
  description = "Name of the RoleBinding that binds the Role to the ServiceAccount."
  value       = kubernetes_role_binding_v1.this.metadata[0].name
}
