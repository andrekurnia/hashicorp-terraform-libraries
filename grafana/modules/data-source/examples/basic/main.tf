module "prometheus" {
  source = "../.."

  project     = var.project
  environment = var.environment
  name_prefix = var.name_prefix

  type       = "prometheus"
  url        = "http://prometheus.monitoring.svc:9090"
  is_default = false
  json_data = {
    httpMethod   = "POST"
    timeInterval = "15s"
  }
}
