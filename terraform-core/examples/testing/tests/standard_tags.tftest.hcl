# Terraform native tests for terraform-core/examples/testing.
# Run with: terraform init && terraform test

variables {
  project     = "demo"
  environment = "dev"
  name_prefix = "demo-app"
  extra_tags  = { cost_center = "cc-1234" }
}

run "standard_tags_are_merged" {
  command = plan

  assert {
    condition     = output.tags["project"] == "demo" && output.tags["environment"] == "dev" && output.tags["managed_by"] == "terraform"
    error_message = "The standard tags project, environment and managed_by must be present."
  }

  assert {
    condition     = output.tags["cost_center"] == "cc-1234"
    error_message = "extra_tags must be merged into the tag map."
  }

  assert {
    condition     = output.name_prefix == "demo-app-dev"
    error_message = "name_prefix must be <name_prefix>-<environment>."
  }
}

run "extra_tags_override_standard_keys" {
  command = plan

  variables {
    extra_tags = { managed_by = "platform-terraform" }
  }

  assert {
    condition     = output.tags["managed_by"] == "platform-terraform"
    error_message = "extra_tags must be merged last so callers can override standard keys."
  }
}

run "rejects_unknown_environment" {
  command = plan

  variables {
    environment = "qa"
  }

  expect_failures = [var.environment]
}
