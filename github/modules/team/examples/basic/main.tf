module "team" {
  source = "../.."

  project     = var.project
  environment = var.environment
  name_prefix = var.name_prefix

  description = "Demo developers team"
  privacy     = "closed"

  members = {
    (var.member_username) = "member"
  }
}
