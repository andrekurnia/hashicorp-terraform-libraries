data "aws_vpc" "default" {
  default = true
}

data "aws_subnets" "default" {
  filter {
    name   = "vpc-id"
    values = [data.aws_vpc.default.id]
  }
}

resource "aws_security_group" "db" {
  name        = "${var.name_prefix}-${var.environment}-db-sg"
  description = "PostgreSQL access from inside the default VPC"
  vpc_id      = data.aws_vpc.default.id

  tags = {
    project     = var.project
    environment = var.environment
    managed_by  = "terraform"
  }
}

resource "aws_vpc_security_group_ingress_rule" "postgres_from_vpc" {
  security_group_id = aws_security_group.db.id
  description       = "PostgreSQL from inside the default VPC"
  ip_protocol       = "tcp"
  from_port         = 5432
  to_port           = 5432
  cidr_ipv4         = data.aws_vpc.default.cidr_block
}

module "rds_postgres" {
  source = "../.."

  project                = var.project
  environment            = var.environment
  name_prefix            = var.name_prefix
  subnet_ids             = data.aws_subnets.default.ids
  vpc_security_group_ids = [aws_security_group.db.id]
  deletion_protection    = var.deletion_protection
  skip_final_snapshot    = var.skip_final_snapshot
}
