output "namespace_name" {
  description = "Name of the created namespace."
  value       = kubernetes_namespace_v1.this.metadata[0].name
}

output "resource_quota_name" {
  description = "Name of the ResourceQuota, or null when none was requested."
  value       = try(kubernetes_resource_quota_v1.this[0].metadata[0].name, null)
}

output "limit_range_name" {
  description = "Name of the LimitRange, or null when none was requested."
  value       = try(kubernetes_limit_range_v1.this[0].metadata[0].name, null)
}
