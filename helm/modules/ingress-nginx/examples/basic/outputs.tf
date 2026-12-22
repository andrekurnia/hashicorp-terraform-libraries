output "release_name" {
  description = "Name of the ingress-nginx Helm release."
  value       = module.ingress_nginx.release_name
}

output "namespace" {
  description = "Namespace that holds the ingress controller."
  value       = module.ingress_nginx.namespace
}

output "ingress_class_name" {
  description = "IngressClass served by the controller."
  value       = module.ingress_nginx.ingress_class_name
}
