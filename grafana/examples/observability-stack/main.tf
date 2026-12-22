module "data_source" {
  source = "../../modules/data-source"

  project     = var.project
  environment = var.environment
  name_prefix = var.name_prefix

  type = "prometheus"
  url  = var.prometheus_url
  json_data = {
    httpMethod   = "POST"
    timeInterval = "15s"
  }
}

module "dashboards" {
  source = "../../modules/folder-dashboard"

  project     = var.project
  environment = var.environment
  name_prefix = var.name_prefix

  dashboards = {
    platform-overview = replace(
      file("${path.module}/dashboards/platform-overview.json"),
      "$${datasource_uid}",
      module.data_source.datasource_uid
    )
  }
}

module "alerting" {
  source = "../../modules/alerting"

  project        = var.project
  environment    = var.environment
  name_prefix    = var.name_prefix
  folder_uid     = module.dashboards.folder_uid
  datasource_uid = module.data_source.datasource_uid

  query_expression = "up == 0"
  for_duration     = "5m"
  email_addresses  = [var.oncall_email]
}
