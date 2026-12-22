output "release_name" {
  description = "Name of the cert-manager Helm release."
  value       = module.release.release_name
}

output "namespace" {
  description = "Namespace that holds cert-manager."
  value       = module.release.release_namespace
}

output "chart_version" {
  description = "Chart version installed."
  value       = module.release.chart_version
}
