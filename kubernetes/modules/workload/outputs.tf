output "deployment_name" {
  description = "Name of the created Deployment."
  value       = kubernetes_deployment_v1.this.metadata[0].name
}

output "service_name" {
  description = "Name of the created Service."
  value       = kubernetes_service_v1.this[0].metadata[0].name
}

output "service_port" {
  description = "Port exposed by the Service."
  value       = kubernetes_service_v1.this[0].spec[0].port[0].port
}
