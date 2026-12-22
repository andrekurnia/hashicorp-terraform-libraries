module "vpc" {
  source = "../.."

  project            = var.project
  environment        = var.environment
  name_prefix        = var.name_prefix
  vpc_cidr           = var.vpc_cidr
  availability_zones = var.availability_zones
}
