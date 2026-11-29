resource "github_repository" "this" {
  name                   = var.repo_name
  description            = local.repo_description
  visibility             = var.visibility
  auto_init              = true
  delete_branch_on_merge = true
  archive_on_destroy     = true
  has_issues             = true
}

resource "github_repository_vulnerability_alerts" "this" {
  repository = github_repository.this.name
}

resource "github_branch_default" "main" {
  repository = github_repository.this.name
  branch     = "main"
}

resource "github_repository_file" "managed" {
  for_each = local.managed_files

  repository          = github_repository.this.name
  branch              = github_branch_default.main.branch
  file                = each.key
  content             = each.value
  commit_message      = "chore(platform): manage ${each.key}"
  overwrite_on_create = true
}

# Initialized once by bootstrap; teams edit this file via PRs to manage their buckets.
resource "github_repository_file" "team_tfvars" {
  repository = github_repository.this.name
  branch     = github_branch_default.main.branch
  file       = "team.auto.tfvars"
  content = templatefile("${path.module}/templates/team.auto.tfvars.tftpl", {
    team_name   = var.team_name
    owner       = var.owner
    cost_center = var.cost_center
    environment = var.environment
  })
  commit_message      = "chore(platform): initialize team.auto.tfvars"
  overwrite_on_create = true

  lifecycle {
    ignore_changes = [content]
  }
}

resource "github_actions_variable" "aws_role_arn" {
  repository    = github_repository.this.name
  variable_name = "AWS_ROLE_ARN"
  value         = var.ci_role_arn
}

resource "github_actions_variable" "aws_region" {
  repository    = github_repository.this.name
  variable_name = "AWS_REGION"
  value         = var.aws_region
}


