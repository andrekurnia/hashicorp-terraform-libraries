locals {
  namespace = coalesce(var.namespace, "${var.name_prefix}-${var.environment}-cert-manager")
}

module "release" {
  source = "../release"

  project        = var.project
  environment    = var.environment
  name_prefix    = var.name_prefix
  release_suffix = "cert-manager"
  namespace      = local.namespace

  chart         = "cert-manager"
  repository    = "https://charts.jetstack.io"
  chart_version = var.chart_version

  set_values = [
    { name = "crds.enabled", value = tostring(var.install_crds), type = "bool" },
    { name = "replicaCount", value = tostring(var.controller_replicas), type = "int" },
  ]

  wait    = var.wait
  timeout = var.timeout
}
