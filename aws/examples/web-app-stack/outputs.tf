output "vpc_id" {
  description = "ID of the VPC that holds the stack."
  value       = module.vpc.vpc_id
}

output "alb_arn" {
  description = "ARN of the Application Load Balancer in front of the web tier."
  value       = module.alb.alb_arn
}

output "alb_dns_name" {
  description = "DNS name of the load balancer. Internal unless certificate_arn makes it internet-facing."
  value       = module.alb.alb_dns_name
}

output "alb_target_group_arn" {
  description = "ARN of the target group that receives web traffic from the load balancer."
  value       = module.alb.target_group_arn
}

output "web_instance_id" {
  description = "ID of the web tier EC2 instance."
  value       = module.web.instance_id
}

output "web_private_ip" {
  description = "Private IP address of the web instance."
  value       = module.web.private_ip
}

output "db_instance_id" {
  description = "Identifier of the RDS instance."
  value       = module.db.db_instance_id
}

output "db_endpoint" {
  description = "Connection endpoint of the database in host:port form."
  value       = module.db.db_endpoint
}

output "db_master_user_secret_arn" {
  description = "ARN of the Secrets Manager secret holding the database master password."
  value       = module.db.master_user_secret_arn
}
