module "standard_tags" {
  source = "../.."

  project     = var.project
  environment = var.environment
  name_prefix = var.name_prefix
  owner       = var.owner
  extra_tags  = var.extra_tags
}
