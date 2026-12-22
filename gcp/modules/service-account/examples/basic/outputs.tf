output "service_account_id" {
  description = "Account ID (short name) of the service account."
  value       = module.service_account.service_account_id
}

output "service_account_email" {
  description = "Email address of the service account."
  value       = module.service_account.service_account_email
}

output "service_account_resource_name" {
  description = "Fully qualified resource name of the service account."
  value       = module.service_account.service_account_resource_name
}

output "iam_member" {
  description = "Member string for further IAM bindings."
  value       = module.service_account.iam_member
}
