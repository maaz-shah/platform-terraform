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

run "creates_separate_state_buckets_and_isolated_team_workspaces" {
  command = apply

  variables {
    aws_region   = "eu-central-1"
    github_owner = "acme-org"
    org_prefix   = "acme"

    teams = [
      {
        name        = "payments"
        owner       = "payments@example.com"
        cost_center = "CC-1234"
        environment = "prod"
      },
      {
        name        = "checkout"
        owner       = "checkout@example.com"
        cost_center = "CC-5678"
        environment = "staging"
      }
    ]
  }

  assert {
    condition     = startswith(output.primary_state_bucket, "state-")
    error_message = "Primary state bucket must start with 'state-'."
  }

  assert {
    condition     = startswith(output.teams_state_bucket, "state-")
    error_message = "Teams state bucket must start with 'state-'."
  }

  assert {
    condition     = output.primary_state_bucket != output.teams_state_bucket
    error_message = "Primary state bucket and teams state bucket must be separate buckets."
  }

  assert {
    condition     = output.team_workspaces["payments"].repo_name == "payments"
    error_message = "Git repository should be created with the team name."
  }

  assert {
    condition     = output.team_workspaces["checkout"].repo_name == "checkout"
    error_message = "Git repository should be created for each team in the team list."
  }

  assert {
    condition     = output.team_workspaces["payments"].state_key == "teams/payments/terraform.tfstate"
    error_message = "Payments team must have an isolated remote state key."
  }

  assert {
    condition     = output.team_workspaces["checkout"].state_key == "teams/checkout/terraform.tfstate"
    error_message = "Checkout team must have an isolated remote state key."
  }

  assert {
    condition     = output.team_workspaces["payments"].state_bucket == output.teams_state_bucket
    error_message = "Team workspace must use the dedicated teams state bucket."
  }
}

run "rejects_duplicate_team_names" {
  command = plan

  variables {
    github_owner = "acme-org"

    teams = [
      {
        name        = "payments"
        owner       = "a@example.com"
        cost_center = "CC-1"
      },
      {
        name        = "payments"
        owner       = "b@example.com"
        cost_center = "CC-2"
      }
    ]
  }

  expect_failures = [
    var.teams,
  ]
}
