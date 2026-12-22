module "namespace" {
  source = "../../modules/namespace"

  project     = var.project
  environment = var.environment
  name_prefix = var.name_prefix

  resource_quota_hard  = { pods = "20", "requests.cpu" = "2", "requests.memory" = "2Gi" }
  limit_range_defaults = { cpu = "500m", memory = "512Mi" }
}

module "rbac" {
  source = "../../modules/rbac"

  project     = var.project
  environment = var.environment
  name_prefix = var.name_prefix
  namespace   = module.namespace.namespace_name

  role_rules = [
    {
      api_groups = [""]
      resources  = ["pods", "configmaps"]
      verbs      = ["get", "list", "watch"]
    }
  ]
}

module "workload" {
  source = "../../modules/workload"

  project     = var.project
  environment = var.environment
  name_prefix = var.name_prefix
  namespace   = module.namespace.namespace_name
  replicas    = var.replicas

  env_vars = {
    APP_ENV = var.environment
  }
}
