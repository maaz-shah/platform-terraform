variable "aws_region" {
  description = "AWS region for bootstrap state buckets and team resources."
  type        = string
  default     = "eu-central-1"
}

variable "aws_access_key" {
  description = "AWS access key ID used by bootstrap to initialize state and resources. Leave null to use standard AWS credential chain."
  type        = string
  default     = null
  sensitive   = true
}

variable "aws_secret_key" {
  description = "AWS secret access key used by bootstrap to initialize state and resources. Leave null to use standard AWS credential chain."
  type        = string
  default     = null
  sensitive   = true
}

variable "aws_session_token" {
  description = "Optional AWS session token for temporary credentials."
  type        = string
  default     = null
  sensitive   = true
}

variable "github_owner" {
  description = "GitHub organization or user name where team repositories are created."
  type        = string
}

variable "github_owner_id" {
  description = "GitHub organization or user ID owning the created repository."
  type        = string
}
variable "github_token" {
  description = "GitHub personal access token or GitHub App token with repo administration permissions. Leave null to use GITHUB_TOKEN."
  type        = string
  default     = null
  sensitive   = true
}

variable "org_prefix" {
  description = "Organization prefix used for naming team resources and state bucket suffixes."
  type        = string
  default     = "acme"

  validation {
    condition     = can(regex("^[a-z0-9][a-z0-9-]{0,10}[a-z0-9]$", var.org_prefix))
    error_message = "org_prefix must be 2-12 lowercase alphanumeric characters or hyphens."
  }
}

variable "repo_name_prefix" {
  description = "Optional prefix prepended to each created team Git repository name."
  type        = string
  default     = ""
}

variable "team_s3_module_source" {
  description = "Terraform module source string injected into each team repository's main.tf for terraform-aws-team-s3. Use a local relative path for development; switch to a git URL when the module is published."
  type        = string
  default     = "git::https://github.com/maaz-shah/terraform-aws-team-s3.git?ref=v1.0.0"
}

variable "create_github_oidc_provider" {
  description = "Whether bootstrap creates the AWS IAM OIDC provider for GitHub Actions."
  type        = bool
  default     = true
}

variable "github_oidc_provider_arn" {
  description = "Existing GitHub Actions OIDC provider ARN when create_github_oidc_provider is false."
  type        = string
  default     = null
}

variable "teams" {
  description = "List of product teams. Each entry provisions a dedicated GitHub repository, Terraform workspace, S3 state prefix, and scoped IAM role."
  type = list(object({
    name            = string
    owner           = string
    cost_center     = string
    environment     = optional(string, "prod")
    repo_visibility = optional(string, "private")
    description     = optional(string, "")
  }))

  default = []

  validation {
    condition = alltrue([
      for team in var.teams : can(regex("^[a-z0-9][a-z0-9-]{1,23}[a-z0-9]$", team.name))
    ])
    error_message = "Each team name must be 3-25 lowercase alphanumeric characters or hyphens."
  }

  validation {
    condition = length(distinct([
      for team in var.teams : team.name
    ])) == length(var.teams)
    error_message = "Team names in var.teams must be unique."
  }

  validation {
    condition = alltrue([
      for team in var.teams : contains(["dev", "staging", "prod"], team.environment)
    ])
    error_message = "Each team's environment must be one of: dev, staging, prod."
  }

  validation {
    condition = alltrue([
      for team in var.teams : contains(["private", "public", "internal"], team.repo_visibility)
    ])
    error_message = "Each team's repo_visibility must be one of: private, public, internal."
  }
}

variable "common_tags" {
  description = "Common tags applied to bootstrap-managed AWS resources."
  type        = map(string)
  default     = {}
}
