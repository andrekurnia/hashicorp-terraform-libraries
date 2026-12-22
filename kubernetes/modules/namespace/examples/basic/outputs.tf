output "namespace_name" {
  description = "Name of the created namespace."
  value       = module.namespace.namespace_name
}

output "resource_quota_name" {
  description = "Name of the ResourceQuota."
  value       = module.namespace.resource_quota_name
}

output "limit_range_name" {
  description = "Name of the LimitRange."
  value       = module.namespace.limit_range_name
}
