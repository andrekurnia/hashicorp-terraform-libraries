module "ingress_nginx" {
  source = "../../modules/ingress-nginx"

  project     = var.project
  environment = var.environment
  name_prefix = var.name_prefix

  controller_replicas = var.controller_replicas
}

module "cert_manager" {
  source = "../../modules/cert-manager"

  project     = var.project
  environment = var.environment
  name_prefix = var.name_prefix
}
