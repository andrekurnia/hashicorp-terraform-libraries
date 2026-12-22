locals {
  account_id = "${var.name_prefix}-${var.environment}-${var.account_suffix}"
}

resource "google_service_account" "this" {
  account_id   = local.account_id
  display_name = coalesce(var.display_name, "Service account ${local.account_id}")
  description  = var.description
  project      = var.project
}

resource "google_project_iam_member" "roles" {
  for_each = toset(var.roles)

  project = var.project
  role    = each.value
  member  = "serviceAccount:${google_service_account.this.email}"
}

resource "google_service_account_iam_member" "workload_identity" {
  for_each = toset(var.workload_identity_members)

  service_account_id = google_service_account.this.name
  role               = "roles/iam.workloadIdentityUser"
  member             = each.value
}

check "account_id_length" {
  assert {
    condition     = length(local.account_id) >= 6 && length(local.account_id) <= 30
    error_message = "The derived service account ID must be 6-30 characters; shorten name_prefix or account_suffix."
  }
}
