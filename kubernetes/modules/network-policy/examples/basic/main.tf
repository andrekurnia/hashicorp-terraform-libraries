module "namespace" {
  source = "../../../namespace"

  project     = var.project
  environment = var.environment
  name_prefix = var.name_prefix
}

module "network_policy" {
  source = "../.."

  project     = var.project
  environment = var.environment
  name_prefix = var.name_prefix
  namespace   = module.namespace.namespace_name

  default_deny_ingress = true
  default_deny_egress  = true
  allow_dns_egress     = true

  allow_ingress_rules = {
    web = {
      ports           = [{ protocol = "TCP", port = "8080" }]
      from_namespaces = [module.namespace.namespace_name]
    }
  }
}
