output "release_name" {
  description = "Name of the Helm release."
  value       = helm_release.this.name
}

output "release_namespace" {
  description = "Namespace the release is installed into."
  value       = helm_release.this.namespace
}

output "release_status" {
  description = "Status of the release after the last apply."
  value       = helm_release.this.status
}

output "chart_version" {
  description = "Chart version installed."
  value       = helm_release.this.version
}
