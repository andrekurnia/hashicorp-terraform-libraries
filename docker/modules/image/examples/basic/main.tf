module "image" {
  source = "../.."

  project       = var.project
  environment   = var.environment
  name_prefix   = var.name_prefix
  image_tag     = var.image_tag
  build_context = "${path.module}/app"
}
