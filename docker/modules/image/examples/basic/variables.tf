variable "docker_host" {
  description = "Docker daemon endpoint. Use unix:///var/run/docker.sock on Linux and macOS, or npipe:////./pipe/docker_engine on Windows."
  type        = string
  default     = "unix:///var/run/docker.sock"
}

variable "project" {
  description = "Short project identifier."
  type        = string
  default     = "demo"
}

variable "environment" {
  description = "Deployment environment. One of dev, staging or prod."
  type        = string
  default     = "dev"
}

variable "name_prefix" {
  description = "Short prefix used to derive the image name."
  type        = string
  default     = "acme-demo"
}

variable "image_tag" {
  description = "Tag applied to the built image."
  type        = string
  default     = "v1"
}
