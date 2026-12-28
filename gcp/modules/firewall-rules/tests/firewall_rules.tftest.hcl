mock_provider "google" {}

variables {
  project     = "example-project"
  environment = "dev"
  name_prefix = "acme-demo"
  network     = "default"
}

run "iap_only_by_default" {
  command = plan

  assert {
    condition     = length(google_compute_firewall.this) == 0
    error_message = "no custom rules should exist when rules is empty."
  }

  assert {
    condition     = google_compute_firewall.allow_iap_ssh[0].name == "acme-demo-dev-allow-iap-ssh"
    error_message = "the IAP SSH rule must be named <name_prefix>-<environment>-allow-iap-ssh."
  }

  assert {
    condition     = contains(google_compute_firewall.allow_iap_ssh[0].source_ranges, "35.235.240.0/20")
    error_message = "the IAP SSH rule must only admit the IAP range 35.235.240.0/20."
  }
}

run "renders_allow_and_deny_rules" {
  command = plan

  variables {
    rules = {
      web = {
        description   = "HTTP and HTTPS from load balancer ranges"
        source_ranges = ["130.211.0.0/22", "35.191.0.0/16"]
        target_tags   = ["web"]
        allow = [
          { protocol = "tcp", ports = ["80", "443"] },
        ]
      }
      deny-admin-egress = {
        direction          = "EGRESS"
        priority           = 2000
        destination_ranges = ["0.0.0.0/0"]
        deny = [
          { protocol = "tcp", ports = ["22", "3389"] },
        ]
      }
    }
  }

  assert {
    condition     = google_compute_firewall.this["web"].name == "acme-demo-dev-web" && google_compute_firewall.this["web"].direction == "INGRESS"
    error_message = "the web rule must be named after its key and default to INGRESS."
  }

  assert {
    condition     = google_compute_firewall.this["deny-admin-egress"].direction == "EGRESS" && google_compute_firewall.this["deny-admin-egress"].priority == 2000
    error_message = "the deny-admin-egress rule must be EGRESS with priority 2000."
  }

  assert {
    condition     = one([for entry in google_compute_firewall.this["web"].allow : entry.protocol]) == "tcp" && length(google_compute_firewall.this["deny-admin-egress"].deny) == 1
    error_message = "allow rules must render an allow block and deny rules a deny block."
  }

  assert {
    condition     = length(google_compute_firewall.this["web"].deny) == 0
    error_message = "an allow rule must not render deny blocks."
  }
}

run "iap_rule_can_be_disabled" {
  command = plan

  variables {
    allow_iap_ssh = false
  }

  assert {
    condition     = length(google_compute_firewall.allow_iap_ssh) == 0
    error_message = "allow_iap_ssh = false must not create the IAP SSH rule."
  }
}

run "rejects_rule_without_source" {
  command = plan

  variables {
    rules = {
      broken = {
        allow = [
          { protocol = "tcp", ports = ["80"] },
        ]
      }
    }
  }

  expect_failures = [var.rules]
}

run "rejects_rule_with_allow_and_deny" {
  command = plan

  variables {
    rules = {
      both = {
        source_ranges = ["10.0.0.0/8"]
        allow         = [{ protocol = "tcp", ports = ["80"] }]
        deny          = [{ protocol = "tcp", ports = ["23"] }]
      }
    }
  }

  expect_failures = [var.rules]
}

run "rejects_unknown_direction" {
  command = plan

  variables {
    rules = {
      sideways = {
        direction     = "SIDEWAYS"
        source_ranges = ["10.0.0.0/8"]
        allow         = [{ protocol = "tcp", ports = ["80"] }]
      }
    }
  }

  expect_failures = [var.rules]
}
