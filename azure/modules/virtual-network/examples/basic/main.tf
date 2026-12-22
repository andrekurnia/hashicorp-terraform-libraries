module "resource_group" {
  source = "../../../resource-group"

  project     = var.project
  environment = var.environment
  name_prefix = var.name_prefix
  location    = var.location
}

module "virtual_network" {
  source = "../.."

  project             = var.project
  environment         = var.environment
  name_prefix         = var.name_prefix
  location            = var.location
  resource_group_name = module.resource_group.resource_group_name
  vnet_address_space  = ["10.20.0.0/16"]

  subnets = {
    app = {
      address_prefixes = ["10.20.1.0/24"]
      nsg_rules = {
        allow-https = {
          priority               = 100
          protocol               = "Tcp"
          destination_port_range = "443"
          source_address_prefix  = "Internet"
        }
      }
    }
    data = {
      address_prefixes = ["10.20.2.0/24"]
      nsg_rules = {
        postgres-from-app = {
          priority               = 100
          protocol               = "Tcp"
          destination_port_range = "5432"
          source_address_prefix  = "10.20.1.0/24"
        }
      }
    }
  }
}
