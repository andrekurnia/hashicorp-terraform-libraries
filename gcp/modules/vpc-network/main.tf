locals {
  name = "${var.name_prefix}-${var.environment}-vpc"

  labels = merge(
    {
      project     = var.project
      environment = var.environment
      managed_by  = "terraform"
    },
    var.labels,
  )
}

resource "google_compute_network" "this" {
  name                    = local.name
  project                 = var.project
  auto_create_subnetworks = false
  routing_mode            = var.routing_mode
}

resource "google_compute_subnetwork" "this" {
  for_each = var.subnets

  name                     = "${var.name_prefix}-${var.environment}-${each.key}"
  project                  = var.project
  region                   = coalesce(each.value.region, var.region)
  network                  = google_compute_network.this.id
  ip_cidr_range            = each.value.cidr_range
  private_ip_google_access = each.value.private_ip_google_access

  dynamic "log_config" {
    for_each = each.value.enable_flow_logs ? [1] : []

    content {
      aggregation_interval = "INTERVAL_5_SEC"
      flow_sampling        = 0.5
      metadata             = "INCLUDE_ALL_METADATA"
    }
  }
}

resource "google_compute_firewall" "allow_iap_ssh" {
  count = var.allow_iap_ssh ? 1 : 0

  name        = "${var.name_prefix}-${var.environment}-allow-iap-ssh"
  project     = var.project
  network     = google_compute_network.this.name
  description = "Allow SSH through Identity-Aware Proxy only"
  direction   = "INGRESS"
  priority    = 1000

  source_ranges = ["35.235.240.0/20"]

  allow {
    protocol = "tcp"
    ports    = ["22"]
  }
}

resource "google_compute_firewall" "allow_internal" {
  count = var.allow_internal ? 1 : 0

  name        = "${var.name_prefix}-${var.environment}-allow-internal"
  project     = var.project
  network     = google_compute_network.this.name
  description = "Allow traffic between subnets of this VPC"
  direction   = "INGRESS"
  priority    = 2000

  source_ranges = [for subnet in var.subnets : subnet.cidr_range]

  allow {
    protocol = "tcp"
    ports    = ["0-65535"]
  }

  allow {
    protocol = "icmp"
  }
}

resource "google_compute_router" "this" {
  name    = "${var.name_prefix}-${var.environment}-router"
  project = var.project
  region  = var.region
  network = google_compute_network.this.id
}

resource "google_compute_router_nat" "this" {
  name                               = "${local.name}-nat"
  project                            = var.project
  region                             = var.region
  router                             = google_compute_router.this.name
  nat_ip_allocate_option             = "AUTO_ONLY"
  source_subnetwork_ip_ranges_to_nat = "ALL_SUBNETWORKS_ALL_IP_RANGES"

  log_config {
    enable = true
    filter = "ERRORS_ONLY"
  }
}
