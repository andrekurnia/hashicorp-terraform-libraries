mock_provider "azurerm" {}

variables {
  project             = "demo"
  environment         = "dev"
  name_prefix         = "acme-demo"
  resource_group_name = "acme-demo-dev-rg"
}

run "hardened_defaults" {
  command = plan

  assert {
    condition     = azurerm_log_analytics_workspace.this.name == "acme-demo-dev-law"
    error_message = "workspace name must follow <name_prefix>-<environment>-law."
  }

  assert {
    condition     = azurerm_log_analytics_workspace.this.sku == "PerGB2018"
    error_message = "the default sku must be PerGB2018."
  }

  assert {
    condition     = azurerm_log_analytics_workspace.this.retention_in_days == 30
    error_message = "the default retention must be the 30-day minimum."
  }

  assert {
    condition     = azurerm_log_analytics_workspace.this.local_authentication_enabled == false
    error_message = "shared-key authentication must be disabled by default."
  }

  assert {
    condition     = azurerm_log_analytics_workspace.this.internet_ingestion_enabled == false && azurerm_log_analytics_workspace.this.internet_query_enabled == false
    error_message = "public ingestion and query must be disabled by default."
  }
}

run "custom_retention_and_cap" {
  command = plan

  variables {
    retention_in_days = 90
    daily_quota_gb    = 5
  }

  assert {
    condition     = azurerm_log_analytics_workspace.this.retention_in_days == 90
    error_message = "retention_in_days must accept values between 30 and 730."
  }

  assert {
    condition     = azurerm_log_analytics_workspace.this.daily_quota_gb == 5
    error_message = "daily_quota_gb must accept a positive cap."
  }
}

run "rejects_short_retention" {
  command = plan

  variables {
    retention_in_days = 7
  }

  expect_failures = [var.retention_in_days]
}

run "rejects_unknown_sku" {
  command = plan

  variables {
    sku = "Free"
  }

  expect_failures = [var.sku]
}

run "rejects_invalid_quota" {
  command = plan

  variables {
    daily_quota_gb = 0
  }

  expect_failures = [var.daily_quota_gb]
}

run "rejects_invalid_resource_group" {
  command = plan

  variables {
    resource_group_name = "bad/group"
  }

  expect_failures = [var.resource_group_name]
}
