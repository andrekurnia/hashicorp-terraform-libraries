locals {
  labels = merge(
    {
      project     = var.project
      environment = var.environment
      managed_by  = "terraform"
    },
    var.labels,
  )

  deny_ingress_name = "${var.name_prefix}-${var.environment}-deny-ingress"
  deny_egress_name  = "${var.name_prefix}-${var.environment}-deny-egress"
  dns_egress_name   = "${var.name_prefix}-${var.environment}-allow-dns-egress"
}

resource "kubernetes_network_policy_v1" "deny_ingress" {
  count = var.default_deny_ingress ? 1 : 0

  metadata {
    name      = local.deny_ingress_name
    namespace = var.namespace
    labels    = local.labels
  }

  spec {
    pod_selector {}
    policy_types = ["Ingress"]
  }
}

resource "kubernetes_network_policy_v1" "deny_egress" {
  count = var.default_deny_egress ? 1 : 0

  metadata {
    name      = local.deny_egress_name
    namespace = var.namespace
    labels    = local.labels
  }

  spec {
    pod_selector {}
    policy_types = ["Egress"]
  }
}

resource "kubernetes_network_policy_v1" "allow_dns_egress" {
  count = var.default_deny_egress && var.allow_dns_egress ? 1 : 0

  metadata {
    name      = local.dns_egress_name
    namespace = var.namespace
    labels    = local.labels
  }

  spec {
    pod_selector {}
    policy_types = ["Egress"]

    egress {
      to {
        namespace_selector {
          match_labels = {
            "kubernetes.io/metadata.name" = var.dns_namespace
          }
        }
      }

      ports {
        protocol = "UDP"
        port     = "53"
      }

      ports {
        protocol = "TCP"
        port     = "53"
      }
    }
  }
}

resource "kubernetes_network_policy_v1" "allow_ingress" {
  for_each = var.allow_ingress_rules

  metadata {
    name      = "${var.name_prefix}-${var.environment}-allow-${each.key}"
    namespace = var.namespace
    labels    = local.labels
  }

  spec {
    pod_selector {}
    policy_types = ["Ingress"]

    ingress {
      dynamic "ports" {
        for_each = each.value.ports

        content {
          protocol = ports.value.protocol
          port     = ports.value.port
        }
      }

      dynamic "from" {
        for_each = each.value.from_namespaces

        content {
          namespace_selector {
            match_labels = {
              "kubernetes.io/metadata.name" = from.value
            }
          }
        }
      }

      dynamic "from" {
        for_each = each.value.cidr == null ? [] : [each.value.cidr]

        content {
          ip_block {
            cidr = from.value
          }
        }
      }
    }
  }
}
