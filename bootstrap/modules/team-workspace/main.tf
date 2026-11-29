module "git_repo" {
  source = "../git-repo"

  repo_name             = local.repo_name
  description           = var.description
  visibility            = var.repo_visibility
  team_name             = var.team_name
  environment           = var.environment
  owner                 = var.owner
  cost_center           = var.cost_center
  org_prefix            = var.org_prefix
  aws_region            = var.aws_region
  teams_state_bucket    = var.teams_state_bucket
  state_key             = local.state_key
  team_s3_module_source = var.team_s3_module_source
  ci_role_arn           = aws_iam_role.team_ci.arn
}
