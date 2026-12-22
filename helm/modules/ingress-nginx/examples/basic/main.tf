module "ingress_nginx" {
  source = "../.."

  project     = var.project
  environment = var.environment
  name_prefix = var.name_prefix

  controller_replicas = 1
}
