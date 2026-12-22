locals {
  name          = "${var.name_prefix}-${var.environment}-${var.tunnel_suffix}"
  cname_target  = "${cloudflare_tunnel.this.id}.cfargotunnel.com"
  dns_hostnames = var.manage_dns ? toset([for r in var.ingress_rules : r.hostname]) : toset([])
}

resource "cloudflare_tunnel" "this" {
  account_id = var.account_id
  name       = local.name
  secret     = var.tunnel_secret
  config_src = "cloudflare"
}

resource "cloudflare_tunnel_config" "this" {
  account_id = var.account_id
  tunnel_id  = cloudflare_tunnel.this.id

  config {
    dynamic "ingress_rule" {
      for_each = var.ingress_rules

      content {
        hostname = ingress_rule.value.hostname
        service  = ingress_rule.value.service
      }
    }

    ingress_rule {
      service = "http_status:404"
    }
  }
}

resource "cloudflare_record" "this" {
  for_each = local.dns_hostnames

  zone_id = var.zone_id
  name    = each.value
  type    = "CNAME"
  content = local.cname_target
  proxied = true
  ttl     = 1
  comment = "Managed by Terraform"
}

check "dns_requires_zone" {
  assert {
    condition     = !var.manage_dns || var.zone_id != null
    error_message = "zone_id must be set when manage_dns is true."
  }
}
