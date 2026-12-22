output "network_name" {
  description = "Name of the VPC that holds the instance."
  value       = module.vpc_network.network_name
}

output "subnet_self_link" {
  description = "Self link of the subnet the instance attaches to."
  value       = module.vpc_network.subnet_self_links["app"]
}

output "instance_id" {
  description = "ID of the Compute Engine instance."
  value       = module.compute_instance.instance_id
}

output "instance_name" {
  description = "Name of the instance."
  value       = module.compute_instance.instance_name
}

output "self_link" {
  description = "Self link of the instance."
  value       = module.compute_instance.self_link
}

output "internal_ip" {
  description = "Internal IP address of the instance."
  value       = module.compute_instance.internal_ip
}
