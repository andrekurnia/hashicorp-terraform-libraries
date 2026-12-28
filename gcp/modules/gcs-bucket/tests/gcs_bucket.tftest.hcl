mock_provider "google" {}

variables {
  project     = "example-project"
  environment = "dev"
  name_prefix = "acme-demo"
}

run "private_versioned_bucket" {
  command = plan

  assert {
    condition     = google_storage_bucket.this.name == "acme-demo-dev-data"
    error_message = "bucket name must follow <name_prefix>-<environment>-<bucket_suffix>."
  }

  assert {
    condition     = google_storage_bucket.this.uniform_bucket_level_access == true
    error_message = "uniform bucket-level access must be enabled."
  }

  assert {
    condition     = google_storage_bucket.this.public_access_prevention == "enforced"
    error_message = "public access prevention must be enforced."
  }

  assert {
    condition     = google_storage_bucket.this.versioning[0].enabled == true
    error_message = "versioning must be enabled by default."
  }

  assert {
    condition     = length(google_storage_bucket.this.lifecycle_rule) == 0 && length(google_storage_bucket.this.encryption) == 0
    error_message = "no lifecycle rule or CMEK should be added by default."
  }
}

run "cmek_and_archived_version_cleanup" {
  command = plan

  variables {
    versioning_enabled       = false
    delete_archived_versions = true
    kms_key_name             = "projects/example-project/locations/us/keyRings/ring/cryptoKeys/key"
  }

  assert {
    condition     = google_storage_bucket.this.versioning[0].enabled == false
    error_message = "versioning_enabled = false must suspend versioning."
  }

  assert {
    condition     = one([for r in google_storage_bucket.this.lifecycle_rule : one(r.action).type]) == "Delete" && one([for r in google_storage_bucket.this.lifecycle_rule : one(r.condition).with_state]) == "ARCHIVED"
    error_message = "delete_archived_versions must add an ARCHIVED delete lifecycle rule."
  }

  assert {
    condition     = one(google_storage_bucket.this.encryption).default_kms_key_name == var.kms_key_name
    error_message = "kms_key_name must configure default CMEK encryption."
  }
}

run "rejects_invalid_project" {
  command = plan

  variables {
    project = "BAD"
  }

  expect_failures = [var.project]
}

run "rejects_unknown_storage_class" {
  command = plan

  variables {
    storage_class = "FROZEN"
  }

  expect_failures = [var.storage_class]
}
