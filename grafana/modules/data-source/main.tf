locals {
  name = "${var.name_prefix}-${var.environment}-${var.datasource_suffix}"
}

resource "grafana_data_source" "this" {
  name = local.name
  type = var.type
  url  = var.url

  access_mode       = var.access_mode
  is_default        = var.is_default
  json_data_encoded = jsonencode(var.json_data)
}
