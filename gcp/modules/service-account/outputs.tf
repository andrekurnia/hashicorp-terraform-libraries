output "service_account_id" {
  description = "Account ID (short name) of the service account."
  value       = google_service_account.this.account_id
}

output "service_account_email" {
  description = "Email address of the service account, used for IAM bindings and workload attachments."
  value       = google_service_account.this.email
}

output "service_account_resource_name" {
  description = "Fully qualified resource name projects/<project>/serviceAccounts/<email>."
  value       = google_service_account.this.name
}

output "iam_member" {
  description = "Member string for IAM bindings: serviceAccount:<email>."
  value       = "serviceAccount:${google_service_account.this.email}"
}
