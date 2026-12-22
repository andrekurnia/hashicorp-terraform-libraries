locals {
  role_name       = "${var.name_prefix}-${var.environment}-${var.role_suffix}"
  provider_arn    = var.create_oidc_provider ? aws_iam_openid_connect_provider.github[0].arn : var.oidc_provider_arn
  provider_exists = var.create_oidc_provider || var.oidc_provider_arn != null

  subjects = concat(
    [for b in var.allowed_branches : "repo:${var.github_repository}:ref:refs/heads/${b}"],
    [for e in var.allowed_environments : "repo:${var.github_repository}:environment:${e}"],
    var.allowed_pull_request ? ["repo:${var.github_repository}:pull_request"] : [],
  )

  tags = merge(
    {
      project     = var.project
      environment = var.environment
      managed_by  = "terraform"
    },
    var.tags,
  )
}

resource "aws_iam_openid_connect_provider" "github" {
  count = var.create_oidc_provider ? 1 : 0

  url            = "https://token.actions.githubusercontent.com"
  client_id_list = ["sts.amazonaws.com"]
  tags           = merge(local.tags, { Name = "github-actions-oidc" })
}

data "aws_iam_policy_document" "assume_role" {
  statement {
    sid     = "GitHubActionsWebIdentity"
    effect  = "Allow"
    actions = ["sts:AssumeRoleWithWebIdentity"]

    principals {
      type        = "Federated"
      identifiers = [local.provider_arn]
    }

    condition {
      test     = "StringEquals"
      variable = "token.actions.githubusercontent.com:aud"
      values   = ["sts.amazonaws.com"]
    }

    condition {
      test     = "StringLike"
      variable = "token.actions.githubusercontent.com:sub"
      values   = local.subjects
    }
  }
}

resource "aws_iam_role" "this" {
  name                 = local.role_name
  description          = "GitHub Actions OIDC role for ${var.github_repository}"
  assume_role_policy   = data.aws_iam_policy_document.assume_role.json
  max_session_duration = var.max_session_duration
  tags                 = merge(local.tags, { Name = local.role_name })
}

resource "aws_iam_role_policy_attachment" "managed" {
  for_each = toset(var.policy_arns)

  role       = aws_iam_role.this.name
  policy_arn = each.value
}

resource "aws_iam_role_policy" "inline" {
  for_each = var.inline_policies

  name   = each.key
  role   = aws_iam_role.this.id
  policy = each.value
}

check "trust_has_subjects" {
  assert {
    condition     = length(local.subjects) > 0
    error_message = "Set at least one of allowed_branches, allowed_environments or allowed_pull_request so the trust policy matches a subject."
  }
}

check "oidc_provider_source" {
  assert {
    condition     = local.provider_exists
    error_message = "Set oidc_provider_arn when create_oidc_provider is false, or set create_oidc_provider to true."
  }
}
