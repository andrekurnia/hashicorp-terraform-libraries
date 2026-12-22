# This root is the "dev" environment. The prod root lives in ../per-env-prod
# and calls the exact same shared module with a different environment value.
locals {
  environment = "dev"
}

module "standard_tags" {
  source = "../../modules/standard-tags"

  project     = var.project
  environment = local.environment
  name_prefix = var.name_prefix
  extra_tags  = var.extra_tags
}

resource "terraform_data" "deployment" {
  input = {
    environment = local.environment
    name        = module.standard_tags.name_prefix
    tags        = module.standard_tags.tags
  }
}
