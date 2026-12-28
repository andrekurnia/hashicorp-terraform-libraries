mock_provider "cloudflare" {}

variables {
  project     = "demo"
  environment = "dev"
  name_prefix = "acme-demo"
  zone_id     = "00000000000000000000000000000000"
  content     = "203.0.113.10"
}

run "proxied_a_record_by_default" {
  command = plan

  assert {
    condition     = cloudflare_record.this.name == "acme-demo-dev"
    error_message = "record name must default to <name_prefix>-<environment>."
  }

  assert {
    condition     = cloudflare_record.this.type == "A" && cloudflare_record.this.proxied == true && cloudflare_record.this.ttl == 1
    error_message = "defaults must be a proxied A record with automatic TTL."
  }
}

run "explicit_cname_record" {
  command = plan

  variables {
    record_name = "app"
    type        = "CNAME"
    content     = "origin.example.com"
    proxied     = false
    ttl         = 300
  }

  assert {
    condition     = cloudflare_record.this.name == "app"
    error_message = "record_name must override the derived name."
  }

  assert {
    condition     = cloudflare_record.this.type == "CNAME" && cloudflare_record.this.proxied == false && cloudflare_record.this.ttl == 300
    error_message = "explicit CNAME settings must be passed through."
  }
}

run "rejects_unknown_type" {
  command = plan

  variables {
    type    = "NS"
    proxied = false
    ttl     = 300
  }

  expect_failures = [var.type]
}

run "rejects_bad_ttl" {
  command = plan

  variables {
    proxied = false
    ttl     = 30
  }

  expect_failures = [var.ttl]
}

run "rejects_bad_zone_id" {
  command = plan

  variables {
    zone_id = "not-a-zone-id"
  }

  expect_failures = [var.zone_id]
}
