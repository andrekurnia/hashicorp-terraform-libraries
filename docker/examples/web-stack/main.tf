module "network" {
  source = "../../modules/network"

  project     = var.project
  environment = var.environment
  name_prefix = var.name_prefix
}

module "web" {
  source = "../../modules/container"

  project          = var.project
  environment      = var.environment
  name_prefix      = var.name_prefix
  container_suffix = "web"
  image            = "nginx:1.27-alpine"
  networks         = [module.network.network_name]

  ports = [{ internal = 80, external = var.web_port }]
  env   = { APP_ENV = var.environment }

  healthcheck = {
    test = ["CMD-SHELL", "wget -q -O /dev/null http://127.0.0.1/ || exit 1"]
  }
}

module "cache" {
  source = "../../modules/container"

  project          = var.project
  environment      = var.environment
  name_prefix      = var.name_prefix
  container_suffix = "cache"
  image            = "redis:7-alpine"
  networks         = [module.network.network_name]
  memory_limit_mb  = 128

  healthcheck = {
    test = ["CMD", "redis-cli", "ping"]
  }
}
