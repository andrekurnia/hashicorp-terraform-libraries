locals {
  db_security_group_name = "${var.name_prefix}-${var.environment}-db"

  tags = {
    project     = var.project
    environment = var.environment
    managed_by  = "terraform"
  }
}

module "vpc" {
  source = "../../modules/vpc"

  project            = var.project
  environment        = var.environment
  name_prefix        = var.name_prefix
  vpc_cidr           = var.vpc_cidr
  availability_zones = var.availability_zones
  single_nat_gateway = true
}

module "alb_security_group" {
  source = "../../modules/security-group"

  project     = var.project
  environment = var.environment
  name_prefix = var.name_prefix
  sg_suffix   = "alb"
  description = "Load balancer ingress for the web tier"
  vpc_id      = module.vpc.vpc_id

  ingress_rules = {
    http = {
      description = "HTTP from allowed clients; redirects to HTTPS when certificate_arn is set"
      ip_protocol = "tcp"
      from_port   = 80
      to_port     = 80
      cidr_ipv4   = var.alb_ingress_cidr
    }
    https = {
      description = "HTTPS from allowed clients; listener exists only when certificate_arn is set"
      ip_protocol = "tcp"
      from_port   = 443
      to_port     = 443
      cidr_ipv4   = var.alb_ingress_cidr
    }
  }
}

module "alb" {
  source = "../../modules/alb"

  project            = var.project
  environment        = var.environment
  name_prefix        = var.name_prefix
  vpc_id             = module.vpc.vpc_id
  subnet_ids         = module.vpc.public_subnet_ids
  security_group_ids = [module.alb_security_group.security_group_id]

  internal                   = var.certificate_arn == null
  certificate_arn            = var.certificate_arn
  target_port                = var.app_port
  health_check_path          = var.health_check_path
  enable_deletion_protection = var.alb_deletion_protection
}

module "web" {
  source = "../../modules/ec2-baseline"

  project         = var.project
  environment     = var.environment
  name_prefix     = var.name_prefix
  instance_suffix = "web"
  ami_id          = var.ami_id
  instance_type   = var.instance_type
  subnet_id       = module.vpc.private_subnet_ids[0]
  vpc_id          = module.vpc.vpc_id
  enable_ssm      = true
}

resource "aws_vpc_security_group_ingress_rule" "web_from_alb" {
  security_group_id            = module.web.security_group_id
  description                  = "Application port from the load balancer security group"
  ip_protocol                  = "tcp"
  from_port                    = var.app_port
  to_port                      = var.app_port
  referenced_security_group_id = module.alb_security_group.security_group_id
  tags                         = merge(local.tags, { Name = "${var.name_prefix}-${var.environment}-web-from-alb" })
}

resource "aws_lb_target_group_attachment" "web" {
  target_group_arn = module.alb.target_group_arn
  target_id        = module.web.instance_id
  port             = var.app_port
}

resource "aws_security_group" "db" {
  name        = local.db_security_group_name
  description = "PostgreSQL access from the web tier only"
  vpc_id      = module.vpc.vpc_id
  tags        = merge(local.tags, { Name = local.db_security_group_name })
}

resource "aws_vpc_security_group_ingress_rule" "db_from_web" {
  security_group_id            = aws_security_group.db.id
  description                  = "PostgreSQL from the web instance security group"
  ip_protocol                  = "tcp"
  from_port                    = 5432
  to_port                      = 5432
  referenced_security_group_id = module.web.security_group_id
}

module "db" {
  source = "../../modules/rds-postgres"

  project                = var.project
  environment            = var.environment
  name_prefix            = var.name_prefix
  instance_class         = var.db_instance_class
  db_name                = var.db_name
  master_username        = var.db_master_username
  deletion_protection    = var.db_deletion_protection
  subnet_ids             = module.vpc.private_subnet_ids
  vpc_security_group_ids = [aws_security_group.db.id]
}
