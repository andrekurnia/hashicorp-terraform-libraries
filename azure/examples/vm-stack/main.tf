module "resource_group" {
  source = "../../modules/resource-group"

  project     = var.project
  environment = var.environment
  name_prefix = var.name_prefix
  location    = var.location
}

module "virtual_network" {
  source = "../../modules/virtual-network"

  project             = var.project
  environment         = var.environment
  name_prefix         = var.name_prefix
  location            = var.location
  resource_group_name = module.resource_group.resource_group_name
  vnet_address_space  = var.vnet_address_space

  subnets = {
    app = {
      address_prefixes = [var.app_subnet_prefix]
    }
  }
}

module "linux_vm" {
  source = "../../modules/linux-vm"

  project             = var.project
  environment         = var.environment
  name_prefix         = var.name_prefix
  location            = var.location
  resource_group_name = module.resource_group.resource_group_name
  subnet_id           = module.virtual_network.subnet_ids["app"]
  admin_username      = var.admin_username
  ssh_public_key      = var.ssh_public_key
  vm_size             = var.vm_size
  create_public_ip    = var.create_public_ip
  allowed_ssh_cidrs   = var.allowed_ssh_cidrs
}
