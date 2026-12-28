mock_provider "kubernetes" {}

variables {
  project     = "demo"
  environment = "dev"
  name_prefix = "acme-demo"
}

run "namespace_without_quota_by_default" {
  command = plan

  assert {
    condition     = kubernetes_namespace_v1.this.metadata[0].name == "acme-demo-dev-app"
    error_message = "namespace name must follow <name_prefix>-<environment>-<namespace_suffix>."
  }

  assert {
    condition     = kubernetes_namespace_v1.this.metadata[0].labels["managed_by"] == "terraform"
    error_message = "namespace must carry the managed_by label."
  }

  assert {
    condition     = length(kubernetes_resource_quota_v1.this) == 0 && length(kubernetes_limit_range_v1.this) == 0
    error_message = "quota and limit range must be skipped when their maps are empty."
  }
}

run "namespace_with_quota_and_limits" {
  command = plan

  variables {
    namespace_suffix     = "api"
    resource_quota_hard  = { pods = "20", "requests.cpu" = "2" }
    limit_range_defaults = { cpu = "500m", memory = "512Mi" }
  }

  assert {
    condition     = kubernetes_namespace_v1.this.metadata[0].name == "acme-demo-dev-api"
    error_message = "namespace_suffix must be appended to the namespace name."
  }

  assert {
    condition     = kubernetes_resource_quota_v1.this[0].metadata[0].name == "acme-demo-dev-api-quota"
    error_message = "quota must be named <namespace>-quota."
  }

  assert {
    condition     = kubernetes_limit_range_v1.this[0].metadata[0].name == "acme-demo-dev-api-limits"
    error_message = "limit range must be named <namespace>-limits."
  }
}

run "rejects_unknown_environment" {
  command = plan

  variables {
    environment = "qa"
  }

  expect_failures = [var.environment]
}

run "rejects_invalid_namespace_suffix" {
  command = plan

  variables {
    namespace_suffix = "Not_A_Label"
  }

  expect_failures = [var.namespace_suffix]
}
