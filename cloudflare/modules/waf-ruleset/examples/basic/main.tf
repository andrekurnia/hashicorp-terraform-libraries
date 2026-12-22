module "waf_ruleset" {
  source = "../.."

  project     = var.project
  environment = var.environment
  name_prefix = var.name_prefix
  zone_id     = var.zone_id

  rules = [
    {
      description = "Block admin path from outside the office"
      expression  = "(http.request.uri.path contains \"/admin\" and ip.src ne 203.0.113.10)"
      action      = "block"
      enabled     = true
    },
  ]
}
