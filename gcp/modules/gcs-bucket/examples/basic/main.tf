module "gcs_bucket" {
  source = "../.."

  project                  = var.project
  environment              = var.environment
  name_prefix              = var.name_prefix
  location                 = var.location
  bucket_suffix            = "data"
  versioning_enabled       = true
  storage_class            = "STANDARD"
  delete_archived_versions = false
}
