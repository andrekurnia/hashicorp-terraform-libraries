module "namespace" {
  source = "../.."

  project     = var.project
  environment = var.environment
  name_prefix = var.name_prefix

  resource_quota_hard  = { pods = "20", "requests.cpu" = "2", "requests.memory" = "2Gi" }
  limit_range_defaults = { cpu = "500m", memory = "512Mi" }
}
