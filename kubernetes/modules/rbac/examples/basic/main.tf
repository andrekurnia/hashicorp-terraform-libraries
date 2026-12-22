module "namespace" {
  source = "../../../namespace"

  project     = var.project
  environment = var.environment
  name_prefix = var.name_prefix
}

module "rbac" {
  source = "../.."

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
