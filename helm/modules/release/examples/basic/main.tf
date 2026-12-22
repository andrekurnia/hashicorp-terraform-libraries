module "release" {
  source = "../.."

  project     = var.project
  environment = var.environment
  name_prefix = var.name_prefix

  release_suffix = "ingress"
  namespace      = "${var.name_prefix}-${var.environment}-ingress"

  chart         = "ingress-nginx"
  repository    = "https://kubernetes.github.io/ingress-nginx"
  chart_version = "4.11.3"

  set_values = [
    { name = "controller.replicaCount", value = "1", type = "int" },
  ]
}
