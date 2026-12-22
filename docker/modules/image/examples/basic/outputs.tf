output "image_id" {
  description = "ID of the built Docker image."
  value       = module.image.image_id
}

output "image_name" {
  description = "Repository and tag of the built Docker image."
  value       = module.image.image_name
}
