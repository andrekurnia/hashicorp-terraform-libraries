module "vpc_network" {
  source = "../../modules/vpc-network"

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

module "service_account" {
  source = "../../modules/service-account"

  project        = var.project
  environment    = var.environment
  name_prefix    = var.name_prefix
  account_suffix = "app"
  roles          = ["roles/logging.logWriter", "roles/monitoring.metricWriter"]
}

module "compute_instance" {
  source = "../../modules/compute-instance"

  project               = var.project
  environment           = var.environment
  name_prefix           = var.name_prefix
  zone                  = var.zone
  machine_type          = "e2-micro"
  subnet                = module.vpc_network.subnet_self_links["app"]
  service_account_email = module.service_account.service_account_email
  deletion_protection   = var.deletion_protection
}
