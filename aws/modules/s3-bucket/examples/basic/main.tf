module "s3_bucket" {
  source = "../.."

  project     = var.project
  environment = var.environment
  name_prefix = var.name_prefix
}
