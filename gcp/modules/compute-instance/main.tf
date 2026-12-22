locals {
  name = "${var.name_prefix}-${var.environment}-${var.instance_suffix}"

  labels = merge(
    {
      project     = var.project
      environment = var.environment
      managed_by  = "terraform"
    },
    var.labels,
  )
}

resource "google_compute_instance" "this" {
  name                      = local.name
  project                   = var.project
  zone                      = var.zone
  machine_type              = var.machine_type
  labels                    = local.labels
  deletion_protection       = var.deletion_protection
  allow_stopping_for_update = true

  boot_disk {
    initialize_params {
      image = "${var.image_project}/${var.image_family}"
      size  = var.boot_disk_size_gb
      type  = var.boot_disk_type
    }
  }

  # No access_config block: the instance has no external IP address.
  network_interface {
    subnetwork = var.subnet
  }

  dynamic "service_account" {
    for_each = var.service_account_email == null ? [] : [var.service_account_email]

    content {
      email  = service_account.value
      scopes = ["cloud-platform"]
    }
  }

  metadata = {
    enable-oslogin = var.enable_os_login ? "TRUE" : "FALSE"
  }

  shielded_instance_config {
    enable_secure_boot          = true
    enable_vtpm                 = true
    enable_integrity_monitoring = true
  }
}
