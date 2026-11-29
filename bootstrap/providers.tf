provider "aws" {
  region     = var.aws_region
  access_key = var.aws_access_key
  secret_key = var.aws_secret_key
  token      = var.aws_session_token

  default_tags {
    tags = merge(var.common_tags, {
      ManagedBy = "terraform"
      Workspace = "bootstrap"
    })
  }
}

provider "github" {
  owner = var.github_owner
  token = var.github_token
}


