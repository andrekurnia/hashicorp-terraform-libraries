output "network_name" {
  description = "Docker network shared by the web and cache containers."
  value       = module.network.network_name
}

output "web_container_name" {
  description = "Name of the nginx container."
  value       = module.web.container_name
}

output "web_url" {
  description = "URL served by the nginx container on the host."
  value       = "http://127.0.0.1:${var.web_port}/"
}

output "cache_container_name" {
  description = "Name of the redis container."
  value       = module.cache.container_name
}

output "cache_container_id" {
  description = "ID of the redis container."
  value       = module.cache.container_id
}
