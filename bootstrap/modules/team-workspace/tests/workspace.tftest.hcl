mock_provider "aws" {
  mock_data "aws_caller_identity" {
    defaults = {
      account_id = "123456789012"
      arn        = "arn:aws:iam::123456789012:root"
      user_id    = "123456789012"
    }
  }
}

mock_provider "github" {}

run "scopes_ci_iam_access_to_team_repo_and_state_prefix" {
  command = apply

  variables {
    team_name                = "payments"
    owner                    = "payments@example.com"
    cost_center              = "CC-1234"
    environment              = "prod"
    org_prefix               = "acme"
    aws_region               = "eu-central-1"
    github_owner             = "acme-org"
    github_oidc_provider_arn = "arn:aws:iam::123456789012:oidc-provider/token.actions.githubusercontent.com"
    teams_state_bucket       = "state-acme-teams-123456789012"
    teams_state_bucket_arn   = "arn:aws:s3:::state-acme-teams-123456789012"
    team_s3_module_source    = "../../terraform-aws-team-s3"
  }

  assert {
    condition     = aws_iam_role.team_ci.name == "ci-acme-payments"
    error_message = "Team CI role must follow naming convention."
  }

  assert {
    condition     = strcontains(aws_iam_role.team_ci.assume_role_policy, "repo:acme-org/payments:*")
    error_message = "Trust policy must restrict OIDC assumption to the team's own GitHub repo."
  }

  assert {
    condition     = strcontains(aws_iam_role_policy.team_ci.policy, "arn:aws:s3:::state-acme-teams-123456789012/teams/payments/*")
    error_message = "IAM policy must grant S3 state access scoped to the team's state key prefix."
  }

  assert {
    condition     = strcontains(aws_iam_role_policy.team_ci.policy, "arn:aws:s3:::acme-payments-*")
    error_message = "IAM policy must scope S3 resource provisioning to this team's prefix."
  }

  assert {
    condition     = !strcontains(aws_iam_role_policy.team_ci.policy, "dynamodb")
    error_message = "Team CI IAM policy must not reference DynamoDB."
  }
}
