module "network" {
  source = "../../../network"

  project     = var.project
  environment = var.environment
  name_prefix = var.name_prefix
}

module "container" {
  source = "../.."

  project     = var.project
  environment = var.environment
  name_prefix = var.name_prefix
  image       = "nginx:1.27-alpine"
  networks    = [module.network.network_name]

  ports = [{ internal = 80, external = var.host_port }]
  env   = { APP_ENV = var.environment }

  healthcheck = {
    test = ["CMD-SHELL", "wget -q -O /dev/null http://127.0.0.1/ || exit 1"]
  }
}
