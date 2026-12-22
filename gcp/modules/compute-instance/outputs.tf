output "instance_id" {
  description = "ID of the Compute Engine instance."
  value       = google_compute_instance.this.id
}

output "instance_name" {
  description = "Name of the instance."
  value       = google_compute_instance.this.name
}

output "self_link" {
  description = "Self link of the instance."
  value       = google_compute_instance.this.self_link
}

output "internal_ip" {
  description = "Internal IP address of the instance."
  value       = try(google_compute_instance.this.network_interface[0].network_ip, null)
}
