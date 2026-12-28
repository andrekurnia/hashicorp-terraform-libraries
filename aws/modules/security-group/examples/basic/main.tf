data "aws_vpc" "default" {
  default = true
}

module "security_group" {
  source = "../.."

  project     = var.project
  environment = var.environment
  name_prefix = var.name_prefix
  sg_suffix   = "app"
  description = "Application tier: HTTPS from RFC 1918 networks only"
  vpc_id      = data.aws_vpc.default.id

  ingress_rules = {
    https-private = {
      description = "HTTPS from private networks"
      ip_protocol = "tcp"
      from_port   = 443
      to_port     = 443
      cidr_ipv4   = "10.0.0.0/8"
    }
  }

  egress_rules = {
    https-outbound = {
      description = "HTTPS outbound only"
      ip_protocol = "tcp"
      from_port   = 443
      to_port     = 443
      cidr_ipv4   = "0.0.0.0/0"
    }
  }
}
