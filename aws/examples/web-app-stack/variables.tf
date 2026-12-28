variable "aws_region" {
  description = "AWS region to deploy into."
  type        = string
  default     = "us-east-1"
}

variable "project" {
  description = "Short project identifier applied to every tag."
  type        = string
  default     = "demo"

  validation {
    condition     = can(regex("^[a-z][a-z0-9-]{1,20}$", var.project))
    error_message = "project must be 2-21 characters: lowercase letters, digits and hyphens, starting with a letter."
  }
}

variable "environment" {
  description = "Deployment environment. One of dev, staging or prod."
  type        = string
  default     = "dev"

  validation {
    condition     = contains(["dev", "staging", "prod"], var.environment)
    error_message = "environment must be one of: dev, staging, prod."
  }
}

variable "name_prefix" {
  description = "Short lowercase prefix for every derived resource name."
  type        = string
  default     = "acme-demo"

  validation {
    condition     = can(regex("^[a-z][a-z0-9-]{1,22}$", var.name_prefix))
    error_message = "name_prefix must be 2-23 characters: lowercase letters, digits and hyphens, starting with a letter."
  }
}

variable "vpc_cidr" {
  description = "IPv4 CIDR block for the VPC."
  type        = string
  default     = "10.20.0.0/16"

  validation {
    condition     = can(cidrhost(var.vpc_cidr, 0)) && can(regex("^([0-9]{1,3}\\.){3}[0-9]{1,3}/(1[6-9]|2[0-4])$", var.vpc_cidr))
    error_message = "vpc_cidr must be a valid IPv4 CIDR block between /16 and /24."
  }
}

variable "availability_zones" {
  description = "Availability zones that receive one public and one private subnet each."
  type        = list(string)
  default     = ["us-east-1a", "us-east-1b"]

  validation {
    condition     = length(var.availability_zones) >= 1 && length(var.availability_zones) <= 4 && length(distinct(var.availability_zones)) == length(var.availability_zones)
    error_message = "availability_zones must contain 1 to 4 distinct zone names."
  }
}

variable "ami_id" {
  description = "AMI ID for the web instance. Region-specific; look up the latest Amazon Linux 2023 AMI in your region."
  type        = string

  validation {
    condition     = can(regex("^ami-[0-9a-f]{8,17}$", var.ami_id))
    error_message = "ami_id must look like ami- followed by 8 to 17 lowercase hex characters."
  }
}

variable "instance_type" {
  description = "EC2 instance type for the web tier."
  type        = string
  default     = "t3.micro"

  validation {
    condition     = can(regex("^[a-z][a-z0-9-]*\\.[a-z0-9]+$", var.instance_type))
    error_message = "instance_type must look like family.size, for example t3.micro."
  }
}

variable "app_port" {
  description = "TCP port the application listens on inside the VPC, used as the target group port and the only port opened to the load balancer."
  type        = number
  default     = 8080

  validation {
    condition     = var.app_port >= 1 && var.app_port <= 65535
    error_message = "app_port must be between 1 and 65535."
  }
}

variable "certificate_arn" {
  description = "ACM certificate ARN for the HTTPS listener. When null the load balancer is internal and HTTP-only; when set it becomes internet-facing with HTTPS on 443 and an HTTP 301 redirect."
  type        = string
  default     = null

  validation {
    condition     = var.certificate_arn == null || can(regex("^arn:aws[a-z-]*:acm:[a-z0-9-]+:[0-9]{12}:certificate/[A-Za-z0-9-]+$", var.certificate_arn))
    error_message = "certificate_arn must be null or an ACM certificate ARN like arn:aws:acm:us-east-1:000000000000:certificate/00000000-0000-0000-0000-000000000000."
  }
}

variable "alb_ingress_cidr" {
  description = "IPv4 CIDR allowed to reach the load balancer on ports 80 and 443. Keep 0.0.0.0/0 only for the internet-facing HTTPS listener; narrow it for internal use."
  type        = string
  default     = "0.0.0.0/0"

  validation {
    condition     = can(cidrhost(var.alb_ingress_cidr, 0)) && can(regex("^([0-9]{1,3}\\.){3}[0-9]{1,3}/([0-9]|[12][0-9]|3[0-2])$", var.alb_ingress_cidr))
    error_message = "alb_ingress_cidr must be a valid IPv4 CIDR block such as 203.0.113.0/24."
  }
}

variable "health_check_path" {
  description = "HTTP path the target group health check requests on the web instance. It must answer with a 200-399 status without authentication."
  type        = string
  default     = "/"

  validation {
    condition     = can(regex("^/[A-Za-z0-9/_.-]*$", var.health_check_path))
    error_message = "health_check_path must start with / and contain only URL path characters."
  }
}

variable "alb_deletion_protection" {
  description = "Block accidental deletion of the load balancer. Set to false and apply before running terraform destroy."
  type        = bool
  default     = true
}

variable "db_instance_class" {
  description = "RDS instance class for PostgreSQL."
  type        = string
  default     = "db.t3.micro"

  validation {
    condition     = can(regex("^db\\.[a-z0-9]+\\.[a-z0-9]+$", var.db_instance_class))
    error_message = "db_instance_class must look like db.t3.micro."
  }
}

variable "db_name" {
  description = "Initial database name created inside the instance."
  type        = string
  default     = "appdb"

  validation {
    condition     = can(regex("^[a-z][a-z0-9_]{0,62}$", var.db_name))
    error_message = "db_name must start with a lowercase letter and contain only lowercase letters, digits and underscores."
  }
}

variable "db_master_username" {
  description = "Master user name for the database. The password is managed by RDS in Secrets Manager."
  type        = string
  default     = "dbadmin"

  validation {
    condition     = can(regex("^[a-z][a-z0-9_]{2,62}$", var.db_master_username))
    error_message = "db_master_username must start with a lowercase letter and be 3-63 characters of lowercase letters, digits and underscores."
  }
}

variable "db_deletion_protection" {
  description = "Block accidental deletion of the database. Set to false and apply before running terraform destroy."
  type        = bool
  default     = true
}
