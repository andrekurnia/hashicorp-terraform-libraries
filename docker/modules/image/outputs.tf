output "image_id" {
  description = "ID of the built Docker image."
  value       = docker_image.this.image_id
}

output "image_name" {
  description = "Repository and tag of the built Docker image."
  value       = docker_image.this.name
}
