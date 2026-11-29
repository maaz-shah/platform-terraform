# Team Onboarding & Offboarding

## Onboarding a New Team

1. Add an entry to `teams` in `bootstrap/teams.auto.tfvars`:

```hcl
teams = [
  {
    name        = "payments"
    owner       = "payments-platform@example.com"
    cost_center = "CC-1234"
    environment = "prod"
  },
  {
    name        = "risk-engine"
    owner       = "risk@example.com"
    cost_center = "CC-5678"
    environment = "prod"
  }
]
```

2. Open a pull request. `bootstrap-plan.yml` validates and plans the new repository, state prefix permissions, and OIDC role.
3. Merge to `main`. `bootstrap-apply.yml` creates the `risk-engine` GitHub repository, seeds its Terraform workspace files, configures GitHub Actions variables (`AWS_ROLE_ARN`, `AWS_REGION`), and grants its CI role access to `teams/risk-engine/terraform.tfstate` in `state-<org_prefix>-teams-<account_id>`.

No changes to `bootstrap/teams.tf` or `terraform-aws-team-s3` are required — scaling from 1 to 300+ teams is purely data-driven via `teams.auto.tfvars`.

## Managing Team S3 Buckets

Once created, the team works exclusively inside their own repository (`<team_name>`):

1. Edit `team.auto.tfvars` (bootstrap ignores changes to `team.auto.tfvars` after initial creation via `lifecycle { ignore_changes = [content] }`).
2. Explicitly declare `visibility = "private"` or `visibility = "public"` for every bucket.
3. Open a pull request — the repository's `.github/workflows/terraform.yml` runs `terraform fmt`, `terraform validate`, and `terraform plan` using its scoped OIDC IAM role.
4. Merge to `main` to apply changes into the team's isolated remote state.

## Offboarding a Team

1. Inside the team repository, empty any non-empty S3 buckets and run `terraform destroy` (or archive/retain data according to compliance policy) so team AWS resources are cleanly removed from `teams/<team_name>/terraform.tfstate`.
2. Remove the team entry from `bootstrap/teams.auto.tfvars` and merge to `main` to revoke the team CI IAM role and archive/remove the workspace binding (note: add `archive_on_destroy = true` on `github_repository` if you prefer archiving over repository deletion).
