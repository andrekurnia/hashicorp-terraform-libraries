output "release_name" {
  description = "Name of the ingress-nginx Helm release."
  value       = module.release.release_name
}

output "namespace" {
  description = "Namespace that holds the ingress controller."
  value       = module.release.release_namespace
}

output "ingress_class_name" {
  description = "IngressClass served by the controller."
  value       = var.ingress_class_name
}
