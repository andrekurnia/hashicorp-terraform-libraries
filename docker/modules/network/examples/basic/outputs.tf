output "network_id" {
  description = "ID of the Docker network."
  value       = module.network.network_id
}

output "network_name" {
  description = "Name of the Docker network."
  value       = module.network.network_name
}
