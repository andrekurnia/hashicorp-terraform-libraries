module "repository" {
  source = "../.."

  project     = var.project
  environment = var.environment
  name_prefix = var.name_prefix

  description        = "Demo repository managed by Terraform"
  gitignore_template = "Terraform"
}
