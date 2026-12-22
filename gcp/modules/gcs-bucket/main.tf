locals {
  bucket_name = "${var.name_prefix}-${var.environment}-${var.bucket_suffix}"

  labels = merge(
    {
      project     = var.project
      environment = var.environment
      managed_by  = "terraform"
    },
    var.labels,
  )
}

resource "google_storage_bucket" "this" {
  name                        = local.bucket_name
  project                     = var.project
  location                    = var.location
  storage_class               = var.storage_class
  uniform_bucket_level_access = true
  public_access_prevention    = "enforced"
  labels                      = local.labels

  versioning {
    enabled = var.versioning_enabled
  }

  dynamic "encryption" {
    for_each = var.kms_key_name == null ? [] : [var.kms_key_name]

    content {
      default_kms_key_name = encryption.value
    }
  }

  dynamic "lifecycle_rule" {
    for_each = var.delete_archived_versions ? [1] : []

    content {
      condition {
        with_state = "ARCHIVED"
      }

      action {
        type = "Delete"
      }
    }
  }
}
