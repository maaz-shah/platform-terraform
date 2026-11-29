data "aws_caller_identity" "current" {}

locals {
  account_id   = data.aws_caller_identity.current.account_id
  repo_name    = "${var.repo_name_prefix}${var.team_name}"
  state_prefix = "teams/${var.team_name}"
  state_key    = "${local.state_prefix}/terraform.tfstate"
}

resource "aws_iam_role" "team_ci" {
  name = "ci-${var.org_prefix}-${var.team_name}"

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Sid    = "GitHubActionsOIDC"
        Effect = "Allow"
        Action = "sts:AssumeRoleWithWebIdentity"
        Principal = {
          Federated = var.github_oidc_provider_arn
        }
        Condition = {
          StringEquals = {
            "token.actions.githubusercontent.com:aud" = "sts.amazonaws.com"
          }
          StringLike = {
            "token.actions.githubusercontent.com:sub" = "repo:${var.github_owner}@${var.github_owner_id}/${local.repo_name}@${module.git_repo.repo_id}:*"
          }
        }
      }
    ]
  })

  tags = {
    Team       = var.team_name
    Owner      = var.owner
    CostCenter = var.cost_center
    Repository = local.repo_name
  }
}

resource "aws_iam_role_policy" "team_ci" {
  name = "team-workspace-access"
  role = aws_iam_role.team_ci.id

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Sid      = "RemoteStateBucketList"
        Effect   = "Allow"
        Action   = "s3:ListBucket"
        Resource = var.teams_state_bucket_arn
        Condition = {
          StringLike = {
            "s3:prefix" = [local.state_prefix, "${local.state_prefix}/*"]
          }
        }
      },
      {
        Sid    = "RemoteStateObjectAccess"
        Effect = "Allow"
        Action = [
          "s3:GetObject",
          "s3:PutObject",
          "s3:DeleteObject",
        ]
        Resource = "${var.teams_state_bucket_arn}/${local.state_prefix}/*"
      },
      {
        Sid    = "TeamS3Provisioning"
        Effect = "Allow"
        Action = "s3:*"
        Resource = [
          "arn:aws:s3:::${var.org_prefix}-${var.team_name}-*",
          "arn:aws:s3:::${var.org_prefix}-${var.team_name}-*/*",
        ]
      },
      {
        Sid      = "TeamIAMProvisioning"
        Effect   = "Allow"
        Action   = "iam:*"
        Resource = "arn:aws:iam::${local.account_id}:role/${var.org_prefix}-${var.team_name}-*"
      },
      {
        Sid      = "CallerIdentityLookup"
        Effect   = "Allow"
        Action   = "sts:GetCallerIdentity"
        Resource = "*"
      }
    ]
  })
}
