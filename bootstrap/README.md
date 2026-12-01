# Bootstrap Workspace

Initializes AWS state infrastructure, GitHub OIDC trust, and per-team Terraform repositories.

## Prerequisites

- Terraform 1.10 or newer.
- An AWS account and one bootstrap identity that can create and manage:
  - S3 buckets and bucket policies
  - IAM OIDC providers
  - IAM roles and inline policies
  - `sts:GetCallerIdentity`
- A GitHub account or organization where repositories may be created.
- A GitHub personal access token (PAT) with access to the target owner and permission to:
  - create and administer repositories
  - create and update repository files
  - create and update GitHub Actions variables

For a personal account, use a classic PAT with `repo` scope. For an organization, an organization member's classic PAT with `repo` and `admin:org` scopes is the usual setup; fine-grained tokens may instead grant the corresponding Repository Administration and Actions variables permissions. A fine-grained token must be authorized for the target organization and repositories it needs to manage.

Do not put credentials in source files or commit them.

## Required Configuration

Create `terraform.tfvars` in this directory. The file is gitignored:

```hcl
aws_region  = "eu-central-1"
org_prefix  = "sup"

github_owner    = "YOUR_GITHUB_OWNER"
github_owner_id = "YOUR_GITHUB_NUMERIC_OWNER_ID"
github_token    = "YOUR_GITHUB_PAT"

# Optional: choose only if you have a temporary AWS session.
# aws_access_key    = "..."
# aws_secret_key    = "..."
# aws_session_token = "..."

# Local development only. Use a published tagged module source for CI.
team_s3_module_source = "git::https://github.com/YOUR_ORG/terraform-aws-team-s3.git?ref=v1.0.0"
```

AWS credentials may instead come from `AWS_ACCESS_KEY_ID`, `AWS_SECRET_ACCESS_KEY`, `AWS_SESSION_TOKEN`, or an AWS profile set in the standard AWS credential chain. If `aws_access_key` and `aws_secret_key` are omitted, leave the corresponding Terraform variables null.

Find the GitHub numeric owner ID with:

```bash
curl -fsSL https://api.github.com/users/YOUR_GITHUB_OWNER | jq -r '.id'
```

For an organization, `api.github.com/orgs/YOUR_GITHUB_OWNER` has the organization ID.

## Initial Local Bootstrap

The bootstrap bucket is needed by Terraform state storage but cannot use itself during the first run. Initialize and apply without a remote backend first:

```bash
cd bootstrap
terraform init -backend=false
terraform validate
terraform plan
terraform apply
```

This creates:

- `state-<org_prefix>-primary-<account_id>` for bootstrap state
- `state-<org_prefix>-teams-<account_id>` for team state
- the GitHub Actions OIDC provider
- configured team repositories and team IAM roles

Record these values from `terraform output`:

- `primary_state_bucket`
- `github_oidc_provider_arn`
- `team_workspaces`

Then update `backend.tf` with the real primary bucket and AWS region:

```hcl
terraform {
  backend "s3" {
    bucket       = "state-sup-primary-YOUR_ACCOUNT_ID"
    key          = "bootstrap/terraform.tfstate"
    region       = "eu-central-1"
    use_lockfile = true
    encrypt      = true
  }
}
```

Migrate the local state to the remote bucket:

```bash
terraform init -migrate-state
terraform plan
```

Do not run state migration until the primary bucket exists and the credentials can read and write it.

## GitHub Actions Credentials

Before enabling `.github/workflows/bootstrap-apply.yml`, configure the GitHub repository variables and secret used by that workflow:

| Name | Type | Required value |
|---|---|---|
| `AWS_BOOTSTRAP_ROLE_ARN` | Variable | ARN of an IAM role trusted to assume through GitHub Actions OIDC |
| `AWS_REGION` | Variable | AWS region, for example `eu-central-1` |
| `TF_GITHUB_OWNER` | Variable | GitHub owner name |
| `TF_GITHUB_OWNER_ID` | Variable | Numeric GitHub owner ID |
| `TEAM_S3_MODULE_SOURCE` | Variable | Tagged module source URL used in generated team repositories |
| `BOOTSTRAP_GITHUB_TOKEN` | Secret | GitHub PAT with repository administration permissions |

The bootstrap IAM role used by GitHub Actions must trust the platform repository and have the same AWS permissions used by local bootstrap. Create the role only after the OIDC provider exists. The repository environment named `production` must also exist if apply is restricted to an environment.

The bootstrap role is separate from each team's generated `ci-<org_prefix>-<team_name>` role.

## Testing Offline

```bash
cd bootstrap
terraform init -backend=false
terraform validate
terraform test
```
