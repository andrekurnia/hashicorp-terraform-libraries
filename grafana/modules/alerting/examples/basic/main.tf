module "folder" {
  source = "../../../folder-dashboard"

  project     = var.project
  environment = var.environment
  name_prefix = var.name_prefix
}

module "alerting" {
  source = "../.."

  project        = var.project
  environment    = var.environment
  name_prefix    = var.name_prefix
  folder_uid     = module.folder.folder_uid
  datasource_uid = var.datasource_uid

  query_expression = "up == 0"
  for_duration     = "5m"
  email_addresses  = [var.oncall_email]
}
