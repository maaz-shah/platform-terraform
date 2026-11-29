# Bootstrap Workspace

Initializes AWS state infrastructure, GitHub OIDC trust, and per-team Terraform repositories.

## Initial Bootstrap (Chicken-and-Egg Flow)

1. Copy `terraform.tfvars.example` to `terraform.tfvars` (gitignored) and fill in your AWS credentials and GitHub settings.
2. Initialize without a remote backend first to create the `state-` S3 buckets and DynamoDB lock tables:

```bash
terraform init -backend=false
terraform apply
```

3. Copy `backend.hcl.example` to `backend.hcl`, update `bucket` and `dynamodb_table` with the `primary_state_bucket` and outputs, and migrate bootstrap's state into AWS:

```bash
terraform init -migrate-state -backend-config=backend.hcl
```

From this point forward, bootstrap's state is stored in `state-<org_prefix>-primary-<account_id>` with locking in `state-<org_prefix>-primary-locks`, while every generated team repository stores its own state in `state-<org_prefix>-teams-<account_id>` under `teams/<team_name>/terraform.tfstate`.

## Testing Offline

```bash
terraform init -backend=false
terraform validate
terraform test
```
