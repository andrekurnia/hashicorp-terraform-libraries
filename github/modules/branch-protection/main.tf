resource "github_branch_protection" "this" {
  repository_id = var.repository
  pattern       = var.branch

  enforce_admins          = var.enforce_admins
  allows_deletions        = false
  allows_force_pushes     = false
  lock_branch             = false
  required_linear_history = var.required_linear_history

  require_conversation_resolution = var.require_conversation_resolution
  require_signed_commits          = var.require_signed_commits

  dynamic "required_pull_request_reviews" {
    for_each = var.require_pull_request_reviews ? [1] : []
    content {
      dismiss_stale_reviews           = var.dismiss_stale_reviews
      require_code_owner_reviews      = var.require_code_owner_reviews
      required_approving_review_count = var.required_approving_review_count
    }
  }

  dynamic "required_status_checks" {
    for_each = var.require_status_checks ? [1] : []
    content {
      strict   = true
      contexts = var.required_status_checks
    }
  }
}

check "status_check_contexts" {
  assert {
    condition     = !var.require_status_checks || length(var.required_status_checks) > 0
    error_message = "Project ${var.project}: required_status_checks must list at least one context when require_status_checks is true."
  }
}
