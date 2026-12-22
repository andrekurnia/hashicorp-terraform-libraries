output "release_name" {
  description = "Name of the Helm release."
  value       = module.release.release_name
}

output "release_namespace" {
  description = "Namespace the release is installed into."
  value       = module.release.release_namespace
}

output "release_status" {
  description = "Status of the release after apply."
  value       = module.release.release_status
}

output "chart_version" {
  description = "Chart version installed."
  value       = module.release.chart_version
}
