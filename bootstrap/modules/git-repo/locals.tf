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