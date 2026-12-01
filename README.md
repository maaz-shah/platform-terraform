# Platform Terraform

Self-service multi-repo Terraform platform that provisions isolated Git repositories, remote S3 state backends, DynamoDB state locking, and least-privilege AWS IAM roles for product teams.

## Architecture

1. **Primary Bootstrap Workspace (`bootstrap/`)**
   - Authenticates to AWS using credentials supplied via Terraform variables (`aws_access_key`, `aws_secret_key`, optional `aws_session_token`) or the standard AWS credential chain.
   - Provisions **two separate S3 state buckets** (both prefixed with `state-`) and **two dedicated DynamoDB lock tables**:
     - `state-<org_prefix>-primary-<account_id>` + `state-<org_prefix>-primary-locks` — stores only the primary bootstrap workspace state.
     - `state-<org_prefix>-teams-<account_id>` + `state-<org_prefix>-teams-locks` — stores remote state for all generated team repositories under `teams/<team_name>/terraform.tfstate`.
   - Provisions the AWS IAM OIDC provider for GitHub Actions.
   - Reads the team registry in `bootstrap/teams.auto.tfvars` and runs the workspace creation block in `bootstrap/teams.tf`.

2. **Team Workspace & Git Repo Modules (`bootstrap/modules/`)**
   - `modules/team-workspace` creates one IAM role per team repository (`ci-<org_prefix>-<team_name>`), trusted via GitHub Actions OIDC strictly for `repo:<github_owner>/<repo_name>:*`.
   - That IAM role grants least-privilege access to:
     - Initialize and read/write ONLY `teams/<team_name>/*` inside `state-<org_prefix>-teams-<account_id>` and lock entries in `state-<org_prefix>-teams-locks`.
     - Provision S3 buckets (`<org_prefix>-<team_name>-*`) and IAM roles (`<org_prefix>-<team_name>-*`) via `terraform-aws-team-s3`.
   - `modules/git-repo` creates the team's GitHub repository named from the team list and seeds it with initial Terraform workspace files (`versions.tf`, `providers.tf`, `variables.tf`, `main.tf`, `outputs.tf`, `team.auto.tfvars`, `.github/workflows/terraform.yml`, `.gitignore`, `README.md`) wired to `terraform-aws-team-s3`.

3. **Reusable S3 & IAM Module (`../terraform-aws-team-s3`)**
   - Consumed by every initialized team repository to manage team-owned S3 buckets (with mandatory explicit `public` or `private` visibility) and a scoped team IAM role.

## Quick Start

See [bootstrap/README.md](bootstrap/README.md) for initial setup and state migration, and [docs/ONBOARDING.md](docs/ONBOARDING.md) for adding, updating, and offboarding teams.

![image] (platform-terraform.jpg)