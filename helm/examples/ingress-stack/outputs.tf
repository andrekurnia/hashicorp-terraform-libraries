output "ingress_release_name" {
  description = "Name of the ingress-nginx Helm release."
  value       = module.ingress_nginx.release_name
}

output "ingress_namespace" {
  description = "Namespace that holds the ingress controller."
  value       = module.ingress_nginx.namespace
}

output "ingress_class_name" {
  description = "IngressClass served by the controller."
  value       = module.ingress_nginx.ingress_class_name
}

output "cert_manager_release_name" {
  description = "Name of the cert-manager Helm release."
  value       = module.cert_manager.release_name
}

output "cert_manager_namespace" {
  description = "Namespace that holds cert-manager."
  value       = module.cert_manager.namespace
}

output "cert_manager_chart_version" {
  description = "cert-manager chart version installed."
  value       = module.cert_manager.chart_version
}
