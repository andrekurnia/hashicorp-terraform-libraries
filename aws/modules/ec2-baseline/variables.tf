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
  description = "Short lowercase prefix used to derive instance, security group and role names."
  type        = string

  validation {
    condition     = can(regex("^[a-z][a-z0-9-]{1,22}$", var.name_prefix))
    error_message = "name_prefix must be 2-23 characters: lowercase letters, digits and hyphens, starting with a letter."
  }
}

variable "instance_suffix" {
  description = "Suffix distinguishing several instances sharing one name_prefix (for example app, web, worker)."
  type        = string
  default     = "app"

  validation {
    condition     = can(regex("^[a-z0-9][a-z0-9-]{0,20}$", var.instance_suffix))
    error_message = "instance_suffix must be 1-21 characters of lowercase letters, digits and hyphens."
  }
}

variable "ami_id" {
  description = "AMI ID for the instance. AMIs are region-specific; resolve it from an SSM public parameter or a data source in the root module."
  type        = string

  validation {
    condition     = can(regex("^ami-[0-9a-f]{8,17}$", var.ami_id))
    error_message = "ami_id must look like ami- followed by 8 to 17 lowercase hex characters."
  }
}

variable "instance_type" {
  description = "EC2 instance type."
  type        = string
  default     = "t3.micro"

  validation {
    condition     = can(regex("^[a-z][a-z0-9-]*\\.[a-z0-9]+$", var.instance_type))
    error_message = "instance_type must look like family.size, for example t3.micro."
  }
}

variable "subnet_id" {
  description = "Subnet to launch the instance in. Use a private subnet for anything that does not need a public IP."
  type        = string
}

variable "vpc_id" {
  description = "VPC that owns the instance security group."
  type        = string
}

variable "ingress_rules" {
  description = "Inbound rules for the instance security group, keyed by a short name. Empty by default (least privilege); manage access with SSM Session Manager instead of opening SSH."
  type = map(object({
    description = string
    ip_protocol = string
    from_port   = optional(number)
    to_port     = optional(number)
    cidr_ipv4   = string
  }))
  default = {}
}

variable "enable_ssm" {
  description = "Create a least-privilege IAM role with AmazonSSMManagedInstanceCore and attach an instance profile so Session Manager works without SSH."
  type        = bool
  default     = true
}

variable "iam_instance_profile_name" {
  description = "Existing instance profile to attach when enable_ssm is false. Ignored when enable_ssm is true."
  type        = string
  default     = null
}

variable "key_name" {
  description = "Optional EC2 key pair name for SSH. Prefer SSM Session Manager; leave null unless you need SSH."
  type        = string
  default     = null
}

variable "associate_public_ip_address" {
  description = "Associate a public IPv4 address with the instance. Off by default."
  type        = bool
  default     = false
}

variable "root_volume_size_gb" {
  description = "Size of the encrypted gp3 root volume in GiB."
  type        = number
  default     = 20

  validation {
    condition     = var.root_volume_size_gb >= 8 && var.root_volume_size_gb <= 16384
    error_message = "root_volume_size_gb must be between 8 and 16384."
  }
}

variable "root_volume_type" {
  description = "EBS volume type for the root volume."
  type        = string
  default     = "gp3"

  validation {
    condition     = contains(["gp3", "gp2", "io2"], var.root_volume_type)
    error_message = "root_volume_type must be one of: gp3, gp2, io2."
  }
}

variable "kms_key_arn" {
  description = "Optional customer-managed KMS key ARN for the root volume. When null, EBS uses the account default AWS managed key."
  type        = string
  default     = null
}

variable "detailed_monitoring" {
  description = "Enable CloudWatch detailed monitoring (one-minute metrics, extra cost)."
  type        = bool
  default     = true
}

variable "tags" {
  description = "Additional tags merged last; keys here override the standard project, environment and managed_by values."
  type        = map(string)
  default     = {}
}
