# This root is the "prod" environment. It shares the module implementation
# with ../per-env-dev but owns a separate state file and tfvars.
locals {
  environment = "prod"
}

module "standard_tags" {
  source = "../../modules/standard-tags"

  project     = var.project
  environment = local.environment
  name_prefix = var.name_prefix
  owner       = var.owner
  extra_tags = merge(
    {
      criticality = "high"
    },
    var.extra_tags,
  )
}

resource "terraform_data" "deployment" {
  input = {
    environment = local.environment
    name        = module.standard_tags.name_prefix
    tags        = module.standard_tags.tags
  }
}
