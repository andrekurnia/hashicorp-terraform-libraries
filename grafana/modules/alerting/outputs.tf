output "contact_point_name" {
  description = "Name of the email contact point."
  value       = grafana_contact_point.this.name
}

output "message_template_name" {
  description = "Name of the notification message template."
  value       = grafana_message_template.this.name
}

output "rule_group_name" {
  description = "Name of the alert rule group."
  value       = grafana_rule_group.this.name
}

output "folder_uid" {
  description = "UID of the folder that holds the rule group."
  value       = var.folder_uid
}
