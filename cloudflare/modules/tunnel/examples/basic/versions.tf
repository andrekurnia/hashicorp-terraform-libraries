terraform {
  required_version = ">= 1.5"

  required_providers {
    cloudflare = {
      source  = "cloudflare/cloudflare"
      version = "~> 4.0"
    }
  }
}

# Credentials come from the CLOUDFLARE_API_TOKEN environment variable.
provider "cloudflare" {}
