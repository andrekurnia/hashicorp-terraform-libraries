module "state_backend" {
  source = "../.."

  project     = var.project
  environment = var.environment
  name_prefix = var.name_prefix
}
