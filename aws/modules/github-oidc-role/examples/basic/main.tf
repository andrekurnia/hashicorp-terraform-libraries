module "github_oidc_role" {
  source = "../.."

  project              = var.project
  environment          = var.environment
  name_prefix          = var.name_prefix
  github_repository    = var.github_repository
  allowed_branches     = ["main"]
  allowed_environments = ["production"]

  inline_policies = {
    "list-buckets" = jsonencode({
      Version = "2012-10-17"
      Statement = [{
        Effect   = "Allow"
        Action   = ["s3:ListAllMyBuckets"]
        Resource = "*"
      }]
    })
  }
}
