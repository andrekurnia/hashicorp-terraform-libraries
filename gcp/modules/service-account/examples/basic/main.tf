module "service_account" {
  source = "../.."

  project        = var.project
  environment    = var.environment
  name_prefix    = var.name_prefix
  account_suffix = "app"
  roles          = ["roles/logging.logWriter"]
}
