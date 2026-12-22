module "repository" {
  source = "../../modules/repository"

  project            = var.project
  environment        = var.environment
  name_prefix        = var.name_prefix
  description        = "Hardened demo repository managed by Terraform"
  gitignore_template = "Terraform"
  topics             = ["demo"]
}

module "branch_protection" {
  source = "../../modules/branch-protection"

  project                = var.project
  repository             = module.repository.repository_name
  branch                 = "main"
  require_status_checks  = true
  required_status_checks = ["ci / validate"]
}

module "team" {
  source = "../../modules/team"

  project     = var.project
  environment = var.environment
  name_prefix = var.name_prefix

  members = {
    (var.member_username) = "member"
  }

  repositories = {
    (module.repository.repository_name) = "push"
  }
}
