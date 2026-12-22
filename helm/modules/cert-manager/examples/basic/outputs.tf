output "release_name" {
  description = "Name of the cert-manager Helm release."
  value       = module.cert_manager.release_name
}

output "namespace" {
  description = "Namespace that holds cert-manager."
  value       = module.cert_manager.namespace
}

output "chart_version" {
  description = "Chart version installed."
  value       = module.cert_manager.chart_version
}
