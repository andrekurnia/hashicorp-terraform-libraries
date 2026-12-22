module "zone_tls" {
  source = "../../modules/zone-tls"

  zone_id = var.zone_id
}

module "dns_record" {
  source = "../../modules/dns-record"

  project     = var.project
  environment = var.environment
  name_prefix = var.name_prefix
  zone_id     = var.zone_id

  record_name = var.record_name
  type        = "A"
  content     = var.origin_ip
  proxied     = true
}

module "waf_ruleset" {
  source = "../../modules/waf-ruleset"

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
    {
      description = "Log requests carrying a legacy debug query flag"
      expression  = "(http.request.uri.query contains \"debug=true\")"
      action      = "log"
      enabled     = true
    },
  ]
}
