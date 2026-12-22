resource "cloudflare_zone_settings_override" "this" {
  zone_id = var.zone_id

  settings {
    ssl                      = var.ssl_mode
    min_tls_version          = var.min_tls_version
    tls_1_3                  = var.tls_1_3_enabled ? "on" : "off"
    always_use_https         = var.always_use_https ? "on" : "off"
    automatic_https_rewrites = "on"

    security_header {
      enabled            = true
      max_age            = var.hsts_max_age
      include_subdomains = var.hsts_include_subdomains
      preload            = var.hsts_preload
      nosniff            = true
    }
  }
}
