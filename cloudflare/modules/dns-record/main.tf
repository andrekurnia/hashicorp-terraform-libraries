locals {
  name = coalesce(var.record_name, "${var.name_prefix}-${var.environment}")
}

resource "cloudflare_record" "this" {
  zone_id  = var.zone_id
  name     = local.name
  type     = var.type
  content  = var.content
  proxied  = var.proxied
  ttl      = var.ttl
  priority = var.priority
  comment  = var.comment
}

check "proxied_record_type" {
  assert {
    condition     = !var.proxied || contains(["A", "AAAA", "CNAME"], var.type)
    error_message = "proxied = true is only valid for A, AAAA and CNAME records."
  }
}

check "proxied_ttl" {
  assert {
    condition     = !var.proxied || var.ttl == 1
    error_message = "Proxied records must use ttl = 1 (automatic)."
  }
}
