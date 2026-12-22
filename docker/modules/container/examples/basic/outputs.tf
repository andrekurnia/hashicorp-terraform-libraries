output "network_name" {
  description = "Docker network the container joins."
  value       = module.network.network_name
}

output "container_id" {
  description = "ID of the Docker container."
  value       = module.container.container_id
}

output "container_name" {
  description = "Name of the Docker container."
  value       = module.container.container_name
}

output "image_id" {
  description = "ID of the Docker image used."
  value       = module.container.image_id
}
