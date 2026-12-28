data "aws_vpc" "default" {
  default = true
}

data "aws_subnets" "default" {
  filter {
    name   = "vpc-id"
    values = [data.aws_vpc.default.id]
  }
}

module "alb_security_group" {
  source = "../../../security-group"

  project     = var.project
  environment = var.environment
  name_prefix = var.name_prefix
  sg_suffix   = "alb"
  description = "Internal load balancer listener"
  vpc_id      = data.aws_vpc.default.id

  ingress_rules = {
    http-from-vpc = {
      description = "HTTP from inside the VPC"
      ip_protocol = "tcp"
      from_port   = 80
      to_port     = 80
      cidr_ipv4   = "10.0.0.0/8"
    }
  }
}

module "alb" {
  source = "../.."

  project            = var.project
  environment        = var.environment
  name_prefix        = var.name_prefix
  vpc_id             = data.aws_vpc.default.id
  subnet_ids         = data.aws_subnets.default.ids
  security_group_ids = [module.alb_security_group.security_group_id]
  target_port        = 8080
}
