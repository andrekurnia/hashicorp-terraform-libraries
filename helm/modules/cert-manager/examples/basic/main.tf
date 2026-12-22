module "cert_manager" {
  source = "../.."

  project     = var.project
  environment = var.environment
  name_prefix = var.name_prefix
}
