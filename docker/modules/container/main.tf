locals {
  name = "${var.name_prefix}-${var.environment}-${var.container_suffix}"
  labels = merge(
    {
      project     = var.project
      environment = var.environment
      managed_by  = "terraform"
    },
    var.labels,
  )
  healthcheck = var.healthcheck == null ? [] : [var.healthcheck]
}

resource "docker_image" "this" {
  name         = var.image
  keep_locally = true
}

resource "docker_container" "this" {
  name    = local.name
  image   = docker_image.this.image_id
  restart = var.restart_policy
  memory  = var.memory_limit_mb > 0 ? "${var.memory_limit_mb}m" : null

  dynamic "ports" {
    for_each = var.ports

    content {
      internal = ports.value.internal
      external = ports.value.external
      protocol = "tcp"
    }
  }

  env = [for key, value in var.env : "${key}=${value}"]

  dynamic "networks_advanced" {
    for_each = toset(var.networks)

    content {
      name = networks_advanced.value
    }
  }

  dynamic "mounts" {
    for_each = var.mounts

    content {
      type      = "bind"
      source    = mounts.value.host_path
      target    = mounts.value.container_path
      read_only = mounts.value.read_only
    }
  }

  dynamic "healthcheck" {
    for_each = local.healthcheck

    content {
      test         = healthcheck.value.test
      interval     = healthcheck.value.interval
      timeout      = healthcheck.value.timeout
      retries      = healthcheck.value.retries
      start_period = healthcheck.value.start_period
    }
  }

  dynamic "labels" {
    for_each = local.labels

    content {
      label = labels.key
      value = labels.value
    }
  }
}
