output "folder_uid" {
  description = "UID of the folder that holds the rule group."
  value       = module.alerting.folder_uid
}

output "contact_point_name" {
  description = "Name of the email contact point."
  value       = module.alerting.contact_point_name
}

output "message_template_name" {
  description = "Name of the notification message template."
  value       = module.alerting.message_template_name
}

output "rule_group_name" {
  description = "Name of the alert rule group."
  value       = module.alerting.rule_group_name
}
