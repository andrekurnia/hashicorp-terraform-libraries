locals {
  name   = coalesce(var.repo_name, "${var.name_prefix}-${var.environment}")
  topics = distinct(concat(["managed-by-terraform", "project-${var.project}", "environment-${var.environment}"], var.topics))
}

resource "github_repository" "this" {
  name        = local.name
  description = var.description
  visibility  = var.visibility

  has_issues   = var.has_issues
  has_wiki     = false
  has_projects = false

  allow_merge_commit     = false
  allow_rebase_merge     = false
  allow_squash_merge     = true
  allow_auto_merge       = false
  delete_branch_on_merge = true
  allow_update_branch    = true

  auto_init          = true
  gitignore_template = var.gitignore_template
  topics             = local.topics
}

resource "github_repository_vulnerability_alerts" "this" {
  count = var.vulnerability_alerts ? 1 : 0

  repository = github_repository.this.name
  enabled    = true
}
