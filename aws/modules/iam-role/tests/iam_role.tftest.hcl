mock_provider "aws" {
  mock_data "aws_iam_policy_document" {
    defaults = {
      json = "{\"Version\":\"2012-10-17\",\"Statement\":[]}"
    }
  }
}

variables {
  project     = "demo"
  environment = "dev"
  name_prefix = "acme-demo"
}

run "named_role_without_profile" {
  command = plan

  variables {
    trusted_service_principals = ["ec2.amazonaws.com"]
  }

  assert {
    condition     = aws_iam_role.this.name == "acme-demo-dev-app"
    error_message = "role name must follow <name_prefix>-<environment>-<role_suffix>."
  }

  assert {
    condition     = length(aws_iam_instance_profile.this) == 0
    error_message = "no instance profile should exist unless create_instance_profile is true."
  }

  assert {
    condition     = aws_iam_role.this.max_session_duration == 3600
    error_message = "default session duration must be one hour."
  }
}

run "role_with_profile_and_suffix" {
  command = plan

  variables {
    trusted_service_principals = ["lambda.amazonaws.com"]
    role_suffix                = "worker"
    create_instance_profile    = true
    max_session_duration       = 7200
  }

  assert {
    condition     = aws_iam_role.this.name == "acme-demo-dev-worker"
    error_message = "role_suffix must be appended to the role name."
  }

  assert {
    condition     = aws_iam_instance_profile.this[0].name == "acme-demo-dev-worker"
    error_message = "the instance profile must reuse the role name."
  }

  assert {
    condition     = aws_iam_role.this.max_session_duration == 7200
    error_message = "max_session_duration must accept values up to 43200."
  }
}

run "rejects_empty_principals" {
  command = plan

  variables {
    trusted_service_principals = []
  }

  expect_failures = [var.trusted_service_principals]
}

run "rejects_short_session" {
  command = plan

  variables {
    trusted_service_principals = ["ec2.amazonaws.com"]
    max_session_duration       = 900
  }

  expect_failures = [var.max_session_duration]
}

run "rejects_bad_path" {
  command = plan

  variables {
    trusted_service_principals = ["ec2.amazonaws.com"]
    path                       = "no-slashes"
  }

  expect_failures = [var.path]
}

run "rejects_bad_policy_arn" {
  command = plan

  variables {
    trusted_service_principals = ["ec2.amazonaws.com"]
    managed_policy_arns        = ["not-an-arn"]
  }

  expect_failures = [var.managed_policy_arns]
}
