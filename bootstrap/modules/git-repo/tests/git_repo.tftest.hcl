mock_provider "github" {}

run "seeds_initial_terraform_workspace_files" {
  command = apply

  variables {
    repo_name             = "payments"
    team_name             = "payments"
    environment           = "prod"
    owner                 = "payments@example.com"
    cost_center           = "CC-1234"
    org_prefix            = "acme"
    aws_region            = "eu-central-1"
    teams_state_bucket    = "state-acme-teams-123456789012"
    state_key             = "teams/payments/terraform.tfstate"
    team_s3_module_source = "../../terraform-aws-team-s3"
    ci_role_arn           = "arn:aws:iam::123456789012:role/ci-acme-payments"
  }

  assert {
    condition     = github_repository.this.name == "payments"
    error_message = "Repository name must match team name."
  }

  assert {
    condition     = strcontains(github_repository_file.managed["versions.tf"].content, "bucket       = \"state-acme-teams-123456789012\"")
    error_message = "versions.tf must point remote backend to the teams state bucket."
  }

  assert {
    condition     = strcontains(github_repository_file.managed["versions.tf"].content, "key          = \"teams/payments/terraform.tfstate\"")
    error_message = "versions.tf must configure an isolated state key."
  }

  assert {
    condition     = strcontains(github_repository_file.managed["versions.tf"].content, "use_lockfile = true")
    error_message = "versions.tf must enable native S3 state locking."
  }

  assert {
    condition     = !strcontains(github_repository_file.managed["versions.tf"].content, "dynamodb_table")
    error_message = "versions.tf must not reference a DynamoDB lock table."
  }

  assert {
    condition     = strcontains(github_repository_file.managed["main.tf"].content, "module \"team_s3\"")
    error_message = "main.tf must invoke terraform-aws-team-s3."
  }

  assert {
    condition     = strcontains(github_repository_file.team_tfvars.content, "visibility = \"private\"")
    error_message = "Starter team.auto.tfvars must explicitly declare visibility."
  }

  assert {
    condition     = github_actions_variable.aws_role_arn.value == "arn:aws:iam::123456789012:role/ci-acme-payments"
    error_message = "GitHub Actions AWS_ROLE_ARN variable must be configured."
  }
}
