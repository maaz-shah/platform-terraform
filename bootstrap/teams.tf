locals {
  teams_by_name = {
    for team in var.teams : team.name => team
  }
}


module "team_workspaces" {
  source   = "./modules/team-workspace"
  for_each = local.teams_by_name

  team_name       = each.value.name
  owner           = each.value.owner
  cost_center     = each.value.cost_center
  environment     = each.value.environment
  repo_visibility = each.value.repo_visibility
  description     = each.value.description

  org_prefix               = var.org_prefix
  repo_name_prefix         = var.repo_name_prefix
  aws_region               = var.aws_region
  github_owner             = var.github_owner
  github_owner_id          = var.github_owner_id
  github_oidc_provider_arn = local.github_oidc_provider_arn

  teams_state_bucket     = aws_s3_bucket.terraform_state["teams"].bucket
  teams_state_bucket_arn = aws_s3_bucket.terraform_state["teams"].arn
  team_s3_module_source  = var.team_s3_module_source
}
