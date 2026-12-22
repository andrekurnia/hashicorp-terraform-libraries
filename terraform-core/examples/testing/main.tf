module "standard_tags" {
  source = "../../modules/standard-tags"

  project     = var.project
  environment = var.environment
  name_prefix = var.name_prefix
  extra_tags  = var.extra_tags
}

resource "terraform_data" "label" {
  input = {
    name = module.standard_tags.name_prefix
    tags = module.standard_tags.tags
  }
}
