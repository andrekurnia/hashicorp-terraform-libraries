module "vpc_network" {
  source = "../../../vpc-network"

  project     = var.project
  environment = var.environment
  name_prefix = var.name_prefix
  region      = var.region

  subnets = {
    data = {
      cidr_range = "10.10.2.0/24"
    }
  }
}

module "cloud_sql" {
  source = "../.."

  project             = var.project
  environment         = var.environment
  name_prefix         = var.name_prefix
  region              = var.region
  network             = module.vpc_network.network_self_link
  deletion_protection = var.deletion_protection
}
