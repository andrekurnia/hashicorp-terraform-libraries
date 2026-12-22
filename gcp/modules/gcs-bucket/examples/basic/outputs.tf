output "bucket_name" {
  description = "Globally unique name of the bucket."
  value       = module.gcs_bucket.bucket_name
}

output "bucket_url" {
  description = "gs:// URL of the bucket."
  value       = module.gcs_bucket.bucket_url
}

output "bucket_self_link" {
  description = "Self link of the bucket."
  value       = module.gcs_bucket.bucket_self_link
}
