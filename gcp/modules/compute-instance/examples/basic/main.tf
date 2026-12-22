module "vpc_network" {
  source = "../../../vpc-network"

  project     = var.project
  environment = var.environment
  name_prefix = var.name_prefix
  region      = var.region

  subnets = {
    app = {
      cidr_range = "10.10.1.0/24"
    }
  }
}

module "compute_instance" {
  source = "../.."

  project             = var.project
  environment         = var.environment
  name_prefix         = var.name_prefix
  zone                = var.zone
  machine_type        = "e2-micro"
  subnet              = module.vpc_network.subnet_self_links["app"]
  deletion_protection = var.deletion_protection
}
