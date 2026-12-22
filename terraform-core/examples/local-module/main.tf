locals {
  services = toset(["api", "worker", "scheduler"])
  tags     = module.standard_tags.tags
}

module "standard_tags" {
  source = "../../modules/standard-tags"

  project     = var.project
  environment = var.environment
  name_prefix = var.name_prefix
  extra_tags  = var.extra_tags
}

# terraform_data is a built-in resource: it stores values in state without
# calling any cloud API, which makes it ideal for learning plan/apply flows.
resource "terraform_data" "service" {
  for_each = local.services

  input = {
    name = "${module.standard_tags.name_prefix}-${each.key}"
    tags = local.tags
  }
}
