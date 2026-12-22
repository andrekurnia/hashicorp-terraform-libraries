output "vpc_id" {
  description = "ID of the VPC."
  value       = module.vpc.vpc_id
}

output "vpc_cidr_block" {
  description = "IPv4 CIDR block of the VPC."
  value       = module.vpc.vpc_cidr_block
}

output "public_subnet_ids" {
  description = "Public subnet IDs in availability zone order."
  value       = module.vpc.public_subnet_ids
}

output "private_subnet_ids" {
  description = "Private subnet IDs in availability zone order."
  value       = module.vpc.private_subnet_ids
}

output "availability_zones" {
  description = "Availability zones used by the subnets."
  value       = module.vpc.availability_zones
}
