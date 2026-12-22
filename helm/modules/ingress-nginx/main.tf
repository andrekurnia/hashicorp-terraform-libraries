locals {
  namespace = coalesce(var.namespace, "${var.name_prefix}-${var.environment}-ingress")
}

module "release" {
  source = "../release"

  project        = var.project
  environment    = var.environment
  name_prefix    = var.name_prefix
  release_suffix = "ingress"
  namespace      = local.namespace

  chart         = "ingress-nginx"
  repository    = "https://kubernetes.github.io/ingress-nginx"
  chart_version = var.chart_version

  set_values = [
    { name = "controller.replicaCount", value = tostring(var.controller_replicas), type = "int" },
    { name = "controller.ingressClassResource.name", value = var.ingress_class_name, type = "string" },
    { name = "controller.metrics.enabled", value = tostring(var.metrics_enabled), type = "bool" },
  ]

  wait    = var.wait
  timeout = var.timeout
}
