locals {
  name = "${var.name_prefix}-${var.environment}-${var.network_suffix}"
  labels = merge(
    {
      project     = var.project
      environment = var.environment
      managed_by  = "terraform"
    },
    var.labels,
  )
}

resource "docker_network" "this" {
  name     = local.name
  driver   = var.driver
  internal = var.internal

  dynamic "labels" {
    for_each = local.labels

    content {
      label = labels.key
      value = labels.value
    }
  }
}
