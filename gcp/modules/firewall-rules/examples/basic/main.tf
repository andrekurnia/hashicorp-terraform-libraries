data "google_compute_network" "default" {
  name = "default"
}

module "firewall_rules" {
  source = "../.."

  project     = var.project
  environment = var.environment
  name_prefix = var.name_prefix
  network     = data.google_compute_network.default.name

  allow_iap_ssh = true

  rules = {
    web = {
      description   = "HTTP and HTTPS from Google load balancer ranges"
      source_ranges = ["130.211.0.0/22", "35.191.0.0/16"]
      target_tags   = ["web"]
      allow = [
        { protocol = "tcp", ports = ["80", "443"] },
      ]
    }
    deny-ssh-from-anywhere = {
      direction          = "EGRESS"
      priority           = 2000
      description        = "Block outbound SSH to the internet"
      destination_ranges = ["0.0.0.0/0"]
      deny = [
        { protocol = "tcp", ports = ["22"] },
      ]
    }
  }
}
