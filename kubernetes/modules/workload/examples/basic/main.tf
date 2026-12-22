module "namespace" {
  source = "../../../namespace"

  project     = var.project
  environment = var.environment
  name_prefix = var.name_prefix
}

module "workload" {
  source = "../.."

  project     = var.project
  environment = var.environment
  name_prefix = var.name_prefix
  namespace   = module.namespace.namespace_name
  replicas    = var.replicas

  env_vars = {
    APP_ENV = var.environment
  }
}
