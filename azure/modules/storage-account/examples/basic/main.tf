module "resource_group" {
  source = "../../../resource-group"

  project     = var.project
  environment = var.environment
  name_prefix = var.name_prefix
  location    = var.location
}

module "storage_account" {
  source = "../.."

  project             = var.project
  environment         = var.environment
  name_prefix         = var.name_prefix
  location            = var.location
  resource_group_name = module.resource_group.resource_group_name

  containers = {
    data = {}
    logs = {}
  }
}
