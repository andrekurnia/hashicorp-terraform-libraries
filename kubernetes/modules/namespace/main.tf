locals {
  name = "${var.name_prefix}-${var.environment}-${var.namespace_suffix}"
  labels = merge(
    {
      project     = var.project
      environment = var.environment
      managed_by  = "terraform"
    },
    var.labels,
  )
}

resource "kubernetes_namespace_v1" "this" {
  metadata {
    name        = local.name
    labels      = local.labels
    annotations = var.annotations
  }
}

resource "kubernetes_resource_quota_v1" "this" {
  count = length(var.resource_quota_hard) > 0 ? 1 : 0

  metadata {
    name      = "${local.name}-quota"
    namespace = kubernetes_namespace_v1.this.metadata[0].name
    labels    = local.labels
  }

  spec {
    hard = var.resource_quota_hard
  }
}

resource "kubernetes_limit_range_v1" "this" {
  count = length(var.limit_range_defaults) > 0 ? 1 : 0

  metadata {
    name      = "${local.name}-limits"
    namespace = kubernetes_namespace_v1.this.metadata[0].name
    labels    = local.labels
  }

  spec {
    limit {
      type            = "Container"
      default         = var.limit_range_defaults
      default_request = var.limit_range_defaults
    }
  }
}
