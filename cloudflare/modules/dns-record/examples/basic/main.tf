module "dns_record" {
  source = "../.."

  project     = var.project
  environment = var.environment
  name_prefix = var.name_prefix
  zone_id     = var.zone_id

  type    = "A"
  content = var.record_content
  proxied = true
}
