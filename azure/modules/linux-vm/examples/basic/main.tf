module "resource_group" {
  source = "../../../resource-group"

  project     = var.project
  environment = var.environment
  name_prefix = var.name_prefix
  location    = var.location
}

module "virtual_network" {
  source = "../../../virtual-network"

  project             = var.project
  environment         = var.environment
  name_prefix         = var.name_prefix
  location            = var.location
  resource_group_name = module.resource_group.resource_group_name
  vnet_address_space  = ["10.20.0.0/16"]

  subnets = {
    app = {
      address_prefixes = ["10.20.1.0/24"]
    }
  }
}

module "linux_vm" {
  source = "../.."

  project             = var.project
  environment         = var.environment
  name_prefix         = var.name_prefix
  location            = var.location
  resource_group_name = module.resource_group.resource_group_name
  subnet_id           = module.virtual_network.subnet_ids["app"]
  ssh_public_key      = var.ssh_public_key
  create_public_ip    = var.create_public_ip
  allowed_ssh_cidrs   = var.allowed_ssh_cidrs
}
