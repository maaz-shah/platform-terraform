output "repo_name" {
  description = "Name of the created GitHub repository."
  value       = module.git_repo.repo_name
}

output "repo_full_name" {
  description = "Full GitHub owner/repo name."
  value       = module.git_repo.repo_full_name
}

output "repo_url" {
  description = "Web URL of the created GitHub repository."
  value       = module.git_repo.html_url
}

output "ci_role_arn" {
  description = "IAM role ARN assumed by this team repository's CI/CD pipeline."
  value       = aws_iam_role.team_ci.arn
}

output "state_bucket" {
  description = "Remote state S3 bucket assigned to this team repository."
  value       = var.teams_state_bucket
}

output "state_key" {
  description = "Remote state S3 object key assigned to this team repository."
  value       = local.state_key
}
