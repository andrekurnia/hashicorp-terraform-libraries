output "network_name" {
  description = "Name of the VPC that holds the stack."
  value       = module.vpc_network.network_name
}

output "subnet_self_link" {
  description = "Self link of the app subnet."
  value       = module.vpc_network.subnet_self_links["app"]
}

output "service_account_email" {
  description = "Email of the dedicated instance service account."
  value       = module.service_account.service_account_email
}

output "instance_name" {
  description = "Name of the Compute Engine instance."
  value       = module.compute_instance.instance_name
}

output "instance_self_link" {
  description = "Self link of the instance."
  value       = module.compute_instance.self_link
}

output "internal_ip" {
  description = "Internal IP address of the instance."
  value       = module.compute_instance.internal_ip
}
