output "alb_arn" {
  description = "ARN of the load balancer."
  value       = module.alb.alb_arn
}

output "alb_arn_suffix" {
  description = "ARN suffix for CloudWatch metrics."
  value       = module.alb.alb_arn_suffix
}

output "alb_dns_name" {
  description = "DNS name of the load balancer."
  value       = module.alb.alb_dns_name
}

output "alb_zone_id" {
  description = "Route 53 alias hosted zone ID."
  value       = module.alb.alb_zone_id
}

output "target_group_arn" {
  description = "ARN of the target group."
  value       = module.alb.target_group_arn
}

output "target_group_name" {
  description = "Name of the target group."
  value       = module.alb.target_group_name
}

output "http_listener_arn" {
  description = "ARN of the HTTP listener."
  value       = module.alb.http_listener_arn
}

output "https_listener_arn" {
  description = "ARN of the HTTPS listener, or null when no certificate is set."
  value       = module.alb.https_listener_arn
}
