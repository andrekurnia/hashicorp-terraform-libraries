module "resource_group" {
  source = "../.."

  project     = var.project
  environment = var.environment
  name_prefix = var.name_prefix
  location    = var.location
}
