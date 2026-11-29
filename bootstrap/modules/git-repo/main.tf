locals {
  repo_description = (
    trimspace(var.description) != ""
    ? var.description
    : "Self-service Terraform workspace for team ${var.team_name}"
  )

  # Platform-managed workspace files kept consistent across all team repositories.
  managed_files = {
    "versions.tf" = templatefile("${path.module}/templates/versions.tf.tftpl", {
      teams_state_bucket = var.teams_state_bucket
      state_key          = var.state_key
      aws_region         = var.aws_region
    })

    "providers.tf" = templatefile("${path.module}/templates/providers.tf.tftpl", {})

    "variables.tf" = templatefile("${path.module}/templates/variables.tf.tftpl", {
      aws_region = var.aws_region
    })

    "main.tf" = templatefile("${path.module}/templates/main.tf.tftpl", {
      team_s3_module_source = var.team_s3_module_source
      org_prefix            = var.org_prefix
      repo_name             = var.repo_name
    })

    "outputs.tf" = templatefile("${path.module}/templates/outputs.tf.tftpl", {})

    ".gitignore" = templatefile("${path.module}/templates/gitignore.tftpl", {})

    ".github/workflows/terraform.yml" = templatefile("${path.module}/templates/terraform.yml.tftpl", {})

    "README.md" = templatefile("${path.module}/templates/README.md.tftpl", {
      team_name          = var.team_name
      repo_name          = var.repo_name
      teams_state_bucket = var.teams_state_bucket
      state_key          = var.state_key
    })
  }
}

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


