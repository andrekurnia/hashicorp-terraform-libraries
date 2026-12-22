module "dashboards" {
  source = "../.."

  project     = var.project
  environment = var.environment
  name_prefix = var.name_prefix

  dashboards = {
    overview = replace(file("${path.module}/dashboard.json"), "$${datasource_uid}", var.datasource_uid)
  }
}
