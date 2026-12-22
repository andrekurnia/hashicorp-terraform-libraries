locals {
  derived_name = "${var.name_prefix}-${var.environment}"

  standard_tags = {
    project     = var.project
    environment = var.environment
    managed_by  = "terraform"
  }

  optional_tags = {
    for key, value in {
      owner       = var.owner
      cost_center = var.cost_center
    } : key => value if value != ""
  }

  tags = merge(local.standard_tags, local.optional_tags, var.extra_tags)
}

check "derived_name_length" {
  assert {
    condition     = length(local.derived_name) <= 32
    error_message = "The derived name (<name_prefix>-<environment>) must not exceed 32 characters so it fits provider naming limits."
  }
}
