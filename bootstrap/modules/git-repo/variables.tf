variable "repo_name" {
  description = "Name of the GitHub repository to create."
  type        = string
}

variable "description" {
  description = "Repository description."
  type        = string
  default     = ""
}

variable "visibility" {
  description = "GitHub repository visibility (private, public, or internal)."
  type        = string
  default     = "private"
}

variable "team_name" {
  description = "Team identifier injected into initial workspace files."
  type        = string
}

variable "environment" {
  description = "Default environment for the team workspace."
  type        = string
}

variable "owner" {
  description = "Team owner email or handle for cost allocation tags."
  type        = string
}

variable "cost_center" {
  description = "Cost center code for cost allocation tags."
  type        = string
}

variable "org_prefix" {
  description = "Organization prefix passed to terraform-aws-team-s3."
  type        = string
}

variable "aws_region" {
  description = "AWS region for the team workspace backend and provider."
  type        = string
}

variable "teams_state_bucket" {
  description = "S3 bucket name where team repositories store their remote state."
  type        = string
}

variable "state_key" {
  description = "S3 object key for this team's remote state."
  type        = string
}

variable "team_s3_module_source" {
  description = "Module source URL for terraform-aws-team-s3."
  type        = string
}

variable "ci_role_arn" {
  description = "IAM role ARN assumed by GitHub Actions in this repository."
  type        = string
}

