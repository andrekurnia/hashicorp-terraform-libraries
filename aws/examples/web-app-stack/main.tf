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

  ingress_rules = {
    app-from-vpc = {
      description = "Application port from inside the VPC"
      ip_protocol = "tcp"
      from_port   = var.app_port
      to_port     = var.app_port
      cidr_ipv4   = var.vpc_cidr
    }
  }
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
