# Platform Terraform

Self-service multi-repo Terraform platform that provisions isolated Git repositories, remote S3 state backends and least-privilege AWS IAM roles for product teams.

## Architecture

1. **Primary Bootstrap Workspace (`bootstrap/`)**
   - Authenticates to AWS using credentials supplied via Terraform variables (`aws_access_key`, `aws_secret_key`, optional `aws_session_token`) or the standard AWS credential chain.
   - Provisions **two separate S3 state buckets** (both prefixed with `state-`):
     - `state-<org_prefix>-primary-<account_id>` stores only the primary bootstrap workspace state.
     - `state-<org_prefix>-teams-<account_id>`  — stores remote state for all generated team repositories under `teams/<team_name>/terraform.tfstate`.
   - Provisions the AWS IAM OIDC provider for GitHub Actions.
   - Reads the team registry in `bootstrap/teams.auto.tfvars` and runs the workspace creation block in `bootstrap/teams.tf`.

2. **Team Workspace & Git Repo Modules (`bootstrap/modules/`)**
   - `modules/team-workspace` creates one IAM role per team repository (`ci-<org_prefix>-<team_name>`), trusted via GitHub Actions OIDC strictly for `repo:<github_owner>/<repo_name>:*`.
   - That IAM role grants least-privilege access to:
     - Initialize and read/write ONLY `teams/<team_name>/*` inside `state-<org_prefix>-teams-<account_id>`.
     - Provision S3 buckets (`<org_prefix>-<team_name>-*`) and IAM roles (`<org_prefix>-<team_name>-*`) via `terraform-aws-team-s3`.
   - `modules/git-repo` creates the team's GitHub repository named from the team list and seeds it with initial Terraform workspace files (`versions.tf`, `providers.tf`, `variables.tf`, `main.tf`, `outputs.tf`, `team.auto.tfvars`, `.github/workflows/terraform.yml`, `.gitignore`, `README.md`) wired to `terraform-aws-team-s3`.

3. **Reusable S3 & IAM Module (`../terraform-aws-team-s3`)**
   - Consumed by every initialized team repository to manage team-owned S3 buckets (with mandatory explicit `public` or `private` visibility) and a scoped team IAM role.

## Quick Start

Before the first apply, set up the bootstrap AWS and GitHub credentials described in [bootstrap/README.md](bootstrap/README.md). At minimum, local bootstrap needs:

- AWS credentials or a profile permitted to create S3 state buckets and IAM OIDC/role resources.
- `github_owner`, the numeric `github_owner_id`, and a PAT stored only in gitignored `bootstrap/terraform.tfvars` or `TF_VAR_*` variables.
- An approved GitHub Actions bootstrap role and the workflow variables listed in the bootstrap guide before using `.github/workflows/bootstrap-apply.yml`.

See [docs/ONBOARDING.md](docs/ONBOARDING.md) for adding, updating, and offboarding teams.

![image](platform-terraform.jpg)