# One root, several workspaces. terraform.workspace selects the environment
# configuration; each workspace gets its own state file.
locals {
  workspace_config = {
    default = {
      environment = "dev"
      extra_tags  = { cost_center = "cc-sandbox" }
    }
    staging = {
      environment = "staging"
      extra_tags  = { cost_center = "cc-staging" }
    }
    prod = {
      environment = "prod"
      extra_tags  = { cost_center = "cc-prod", criticality = "high" }
    }
  }

  config = lookup(local.workspace_config, terraform.workspace, local.workspace_config["default"])
}

module "standard_tags" {
  source = "../../modules/standard-tags"

  project     = var.project
  environment = local.config.environment
  name_prefix = var.name_prefix
  extra_tags  = merge(local.config.extra_tags, var.extra_tags)
}

resource "terraform_data" "deployment" {
  input = {
    workspace   = terraform.workspace
    environment = local.config.environment
    name        = module.standard_tags.name_prefix
    tags        = module.standard_tags.tags
  }
}
