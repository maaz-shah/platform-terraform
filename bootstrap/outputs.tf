output "primary_state_bucket" {
  description = "S3 bucket dedicated to the primary bootstrap Terraform state."
  value       = aws_s3_bucket.terraform_state["primary"].bucket
}

output "teams_state_bucket" {
  description = "S3 bucket storing isolated remote state files for all team repositories."
  value       = aws_s3_bucket.terraform_state["teams"].bucket
}

output "github_oidc_provider_arn" {
  description = "ARN of the GitHub Actions OIDC identity provider."
  value       = local.github_oidc_provider_arn
}

output "team_workspaces" {
  description = "Provisioned team repositories, remote state keys, and scoped IAM role ARNs."
  value       = module.team_workspaces
}
