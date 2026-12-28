variable "project" {
  description = "Short project identifier applied to every tag."
  type        = string

  validation {
    condition     = can(regex("^[a-z][a-z0-9-]{1,20}$", var.project))
    error_message = "project must be 2-21 characters: lowercase letters, digits and hyphens, starting with a letter."
  }
}

variable "environment" {
  description = "Deployment environment. One of dev, staging or prod."
  type        = string

  validation {
    condition     = contains(["dev", "staging", "prod"], var.environment)
    error_message = "environment must be one of: dev, staging, prod."
  }
}

variable "name_prefix" {
  description = "Short lowercase prefix used to derive the load balancer and target group names."
  type        = string

  validation {
    condition     = can(regex("^[a-z][a-z0-9-]{1,20}$", var.name_prefix))
    error_message = "name_prefix must be 2-21 characters: lowercase letters, digits and hyphens, starting with a letter."
  }
}

variable "alb_suffix" {
  description = "Suffix distinguishing several load balancers that share one name_prefix (for example public, internal)."
  type        = string
  default     = "lb"

  validation {
    condition     = can(regex("^[a-z0-9][a-z0-9-]{0,12}$", var.alb_suffix))
    error_message = "alb_suffix must be 1-13 characters of lowercase letters, digits and hyphens."
  }
}

variable "internal" {
  description = "Keep the load balancer internal (no public IP). Set false only for internet-facing entry points."
  type        = bool
  default     = true
}

variable "vpc_id" {
  description = "VPC that owns the target group."
  type        = string

  validation {
    condition     = can(regex("^vpc-[0-9a-f]{8,17}$", var.vpc_id))
    error_message = "vpc_id must look like a VPC identifier such as vpc-0123456789abcdef0."
  }
}

variable "subnet_ids" {
  description = "Subnets for the load balancer. Application Load Balancers need at least two subnets in different availability zones."
  type        = list(string)

  validation {
    condition     = length(var.subnet_ids) >= 2 && length(distinct(var.subnet_ids)) == length(var.subnet_ids)
    error_message = "subnet_ids must contain at least two distinct subnet IDs."
  }
}

variable "security_group_ids" {
  description = "Security groups attached to the load balancer. Use the security-group module to allow only the intended listeners."
  type        = list(string)

  validation {
    condition     = length(var.security_group_ids) >= 1
    error_message = "security_group_ids must contain at least one security group ID."
  }
}

variable "listener_port" {
  description = "Port of the HTTP listener. Ignored for HTTPS, which always listens on 443."
  type        = number
  default     = 80

  validation {
    condition     = var.listener_port >= 1 && var.listener_port <= 65535 && var.listener_port != 443
    error_message = "listener_port must be between 1 and 65535 and must not be 443."
  }
}

variable "target_port" {
  description = "Port the backend instances listen on."
  type        = number
  default     = 8080

  validation {
    condition     = var.target_port >= 1 && var.target_port <= 65535
    error_message = "target_port must be between 1 and 65535."
  }
}

variable "target_protocol" {
  description = "Protocol used to reach targets and run health checks: HTTP or HTTPS."
  type        = string
  default     = "HTTP"

  validation {
    condition     = contains(["HTTP", "HTTPS"], var.target_protocol)
    error_message = "target_protocol must be HTTP or HTTPS."
  }
}

variable "health_check_path" {
  description = "Path the target group requests to decide whether an instance is healthy."
  type        = string
  default     = "/"

  validation {
    condition     = can(regex("^/[A-Za-z0-9._~%/-]{0,120}$", var.health_check_path))
    error_message = "health_check_path must start with / and contain only URL path characters."
  }
}

variable "health_check_matcher" {
  description = "HTTP status codes treated as healthy, for example 200 or 200-399."
  type        = string
  default     = "200-399"

  validation {
    condition     = can(regex("^[0-9]{3}(-[0-9]{3})?(,[0-9]{3}(-[0-9]{3})?)*$", var.health_check_matcher))
    error_message = "health_check_matcher must be a code or range such as 200 or 200-399, optionally comma-separated."
  }
}

variable "deregistration_delay" {
  description = "Seconds the load balancer waits before removing a draining target."
  type        = number
  default     = 30

  validation {
    condition     = var.deregistration_delay >= 0 && var.deregistration_delay <= 3600
    error_message = "deregistration_delay must be between 0 and 3600 seconds."
  }
}

variable "idle_timeout" {
  description = "Idle connection timeout in seconds."
  type        = number
  default     = 60

  validation {
    condition     = var.idle_timeout >= 1 && var.idle_timeout <= 4000
    error_message = "idle_timeout must be between 1 and 4000 seconds."
  }
}

variable "enable_deletion_protection" {
  description = "Block accidental deletion of the load balancer. Set false and apply before terraform destroy."
  type        = bool
  default     = true
}

variable "enable_http2" {
  description = "Enable HTTP/2 for HTTPS listeners."
  type        = bool
  default     = true
}

variable "enable_cross_zone_load_balancing" {
  description = "Distribute traffic evenly across all enabled availability zones."
  type        = bool
  default     = true
}

variable "certificate_arn" {
  description = "ACM certificate ARN for the HTTPS listener. When null the load balancer serves only HTTP on listener_port. When set, port 443 terminates TLS and the HTTP listener redirects to HTTPS."
  type        = string
  default     = null

  validation {
    condition     = var.certificate_arn == null || can(regex("^arn:aws[a-z-]*:acm:[a-z0-9-]+:[0-9]{12}:certificate/.+$", var.certificate_arn))
    error_message = "certificate_arn must be null or a valid ACM certificate ARN."
  }
}

variable "ssl_policy" {
  description = "TLS security policy for the HTTPS listener. The default requires TLS 1.2 or newer and prefers TLS 1.3."
  type        = string
  default     = "ELBSecurityPolicy-TLS13-1-2-2021-06"

  validation {
    condition     = can(regex("^ELBSecurityPolicy-[A-Za-z0-9-]+$", var.ssl_policy))
    error_message = "ssl_policy must be an ELB security policy name such as ELBSecurityPolicy-TLS13-1-2-2021-06."
  }
}

variable "tags" {
  description = "Additional tags merged last; keys here override the standard project, environment and managed_by values."
  type        = map(string)
  default     = {}
}
