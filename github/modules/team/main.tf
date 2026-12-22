locals {
  name = "${var.name_prefix}-${var.environment}-${var.team_suffix}"
}

resource "github_team" "this" {
  name        = local.name
  description = var.description
  privacy     = var.privacy
}

resource "github_team_membership" "this" {
  for_each = var.members

  team_id  = github_team.this.id
  username = each.key
  role     = each.value
}

resource "github_team_repository" "this" {
  for_each = var.repositories

  team_id    = github_team.this.id
  repository = each.key
  permission = each.value
}
