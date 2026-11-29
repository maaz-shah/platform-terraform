variable "team_name" {
  description = "Unique team identifier."
  type        = string
}

variable "owner" {
  description = "Team owner email or handle."
  type        = string
}

variable "cost_center" {
  description = "Cost center code."
  type        = string
}

variable "environment" {
  description = "Default environment for the team workspace."
  type        = string
}

variable "repo_visibility" {
  description = "GitHub repository visibility (private, public, internal)."
  type        = string
  default     = "private"
}

variable "description" {
  description = "Repository description."
  type        = string
  default     = ""
}

variable "org_prefix" {
  description = "Organization prefix used for resource naming."
  type        = string
}

variable "repo_name_prefix" {
  description = "Optional prefix prepended to the created repository name."
  type        = string
  default     = ""
}

variable "aws_region" {
  description = "AWS region for the team workspace."
  type        = string
}

variable "github_owner" {
  description = "GitHub organization or user owning the created repository."
  type        = string
}
variable "github_owner_id" {
  description = "GitHub organization or user ID owning the created repository."
  type        = string
}

variable "github_oidc_provider_arn" {
  description = "ARN of the AWS IAM OIDC provider for GitHub Actions."
  type        = string
}

variable "teams_state_bucket" {
  description = "Name of the S3 bucket storing team Terraform state files."
  type        = string
}

variable "teams_state_bucket_arn" {
  description = "ARN of the S3 bucket storing team Terraform state files."
  type        = string
}

variable "team_s3_module_source" {
  description = "Module source string for terraform-aws-team-s3."
  type        = string
}
