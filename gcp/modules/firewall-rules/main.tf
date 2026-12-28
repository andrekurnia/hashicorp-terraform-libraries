locals {
  labels = merge(
    {
      project     = var.project
      environment = var.environment
      managed_by  = "terraform"
    },
    var.labels,
  )

  iap_ssh_name = "${var.name_prefix}-${var.environment}-allow-iap-ssh"
}

resource "google_compute_firewall" "this" {
  for_each = var.rules

  name        = "${var.name_prefix}-${var.environment}-${each.key}"
  project     = var.project
  network     = var.network
  description = each.value.description
  direction   = each.value.direction
  priority    = each.value.priority
  disabled    = each.value.disabled

  source_ranges      = each.value.direction == "INGRESS" && length(each.value.source_ranges) > 0 ? each.value.source_ranges : null
  destination_ranges = each.value.direction == "EGRESS" && length(each.value.destination_ranges) > 0 ? each.value.destination_ranges : null
  source_tags        = each.value.direction == "INGRESS" && length(each.value.source_tags) > 0 ? each.value.source_tags : null
  target_tags        = length(each.value.target_tags) > 0 ? each.value.target_tags : null

  dynamic "allow" {
    for_each = each.value.allow

    content {
      protocol = allow.value.protocol
      ports    = length(allow.value.ports) > 0 ? allow.value.ports : null
    }
  }

  dynamic "deny" {
    for_each = each.value.deny

    content {
      protocol = deny.value.protocol
      ports    = length(deny.value.ports) > 0 ? deny.value.ports : null
    }
  }
}

resource "google_compute_firewall" "allow_iap_ssh" {
  count = var.allow_iap_ssh ? 1 : 0

  name        = local.iap_ssh_name
  project     = var.project
  network     = var.network
  description = "Allow SSH through Identity-Aware Proxy only"
  direction   = "INGRESS"
  priority    = 1000

  source_ranges = ["35.235.240.0/20"]

  allow {
    protocol = "tcp"
    ports    = ["22"]
  }
}
