locals {
  name = "${var.name_prefix}-${var.environment}-${var.release_suffix}"
}

resource "helm_release" "this" {
  name       = local.name
  namespace  = var.namespace
  chart      = var.chart
  repository = var.repository
  version    = var.chart_version

  create_namespace = var.create_namespace
  atomic           = var.atomic
  cleanup_on_fail  = true
  wait             = var.wait
  timeout          = var.timeout
  max_history      = var.max_history

  values = var.values

  dynamic "set" {
    for_each = var.set_values

    content {
      name  = set.value.name
      value = set.value.value
      type  = set.value.type
    }
  }
}
