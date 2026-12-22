locals {
  name = "${var.name_prefix}-${var.environment}-waf"
}

resource "cloudflare_ruleset" "this" {
  zone_id = var.zone_id
  name    = local.name
  kind    = "zone"
  phase   = "http_request_firewall_custom"

  dynamic "rules" {
    for_each = var.rules

    content {
      action      = rules.value.action
      description = rules.value.description
      expression  = rules.value.expression
      enabled     = rules.value.enabled
    }
  }
}
