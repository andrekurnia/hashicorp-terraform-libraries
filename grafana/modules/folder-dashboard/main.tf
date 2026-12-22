locals {
  title = coalesce(var.title, "${var.name_prefix}-${var.environment}-${var.folder_suffix}")
}

resource "grafana_folder" "this" {
  title = local.title
}

resource "grafana_dashboard" "this" {
  for_each = var.dashboards

  folder      = grafana_folder.this.uid
  config_json = each.value
  overwrite   = true
}
