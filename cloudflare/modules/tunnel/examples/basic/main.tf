module "tunnel" {
  source = "../.."

  project     = var.project
  environment = var.environment
  name_prefix = var.name_prefix
  account_id  = var.account_id

  tunnel_secret = var.tunnel_secret
  manage_dns    = false

  ingress_rules = [
    {
      hostname = "app.example.com"
      service  = var.origin_service
    },
  ]
}
