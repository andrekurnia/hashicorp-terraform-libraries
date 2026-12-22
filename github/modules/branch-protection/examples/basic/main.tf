module "branch_protection" {
  source = "../.."

  project    = var.project
  repository = var.repository

  branch                          = "main"
  enforce_admins                  = true
  require_status_checks           = true
  required_status_checks          = ["ci / validate"]
  require_conversation_resolution = true
}
