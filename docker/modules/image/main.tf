locals {
  repository = "${var.name_prefix}-${var.environment}-${var.image_suffix}"
  image_name = "${local.repository}:${var.image_tag}"
}

resource "docker_image" "this" {
  name         = local.image_name
  keep_locally = true

  build {
    context    = var.build_context
    dockerfile = var.dockerfile
    build_args = var.build_args
  }
}
