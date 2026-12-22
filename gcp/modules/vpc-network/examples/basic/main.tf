module "vpc_network" {
  source = "../.."

  project     = var.project
  environment = var.environment
  name_prefix = var.name_prefix
  region      = var.region

  subnets = {
    app = {
      cidr_range = "10.10.1.0/24"
    }
    data = {
      cidr_range = "10.10.2.0/24"
    }
  }
}
