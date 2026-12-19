# Bootstrap runbook

This is a manual, two-local-apply bootstrap. No apply may be run from a CI runner.

## Order

1. Run `scripts/preflight.sh` locally. Resolve every FAIL.
2. Enable required APIs (Z1) or run the project-services module locally if not already applied.
3. Apply the state bucket module locally with an authorized human administrator.
4. Migrate its state to `gs://tagwuid-dev-tfstate` using prefix `bootstrap/state-bucket`.
5. Apply the WIF module locally with the same administrator.
6. Migrate WIF state to prefix `bootstrap/wif`.
7. Configure GitHub Environment `dev` with required reviewers.

## State bucket: first local apply

```bash
cd terraform/bootstrap/state-bucket
terraform init
terraform fmt
terraform validate
terraform plan -var="project_id=tagwuid-dev"
# After review and explicit authorization:
terraform apply -var="project_id=tagwuid-dev"
```

Do not run apply until the preflight report is fully green.

### Migrate state

Create `backend.tf` only after the bucket exists, or pass the backend configuration on the command line:

```hcl
terraform {
  backend "gcs" {
    bucket = "tagwuid-dev-tfstate"
    prefix = "bootstrap/state-bucket"
  }
}
```

```bash
terraform init -migrate-state
terraform validate
```

Keep `.tfstate`, `.terraform/`, and `*.tfvars` out of Git.

## WIF: second and final local bootstrap

Apply `terraform/bootstrap/wif` only after the state bucket backend is usable:

```bash
cd terraform/bootstrap/wif
terraform init
terraform fmt
terraform validate
terraform plan -var="project_id=tagwuid-dev"
terraform apply -var="project_id=tagwuid-dev"
```

Then migrate its state:

```bash
terraform init -migrate-state
```

The `terraform/bootstrap/wif` backend must use prefix `bootstrap/wif`.

Do not perform any other local Terraform apply. All normal environment changes run in CI from the protected apply workflow.

## Repository information needed before WIF

- GitHub organization: `Tagwuid`
- Repositories for plan credentials: `infra`, `backend`, `ai`
- Protected environment: `dev`
- Health paths: `TODO-CONFIRM`
- `live` repository location: TODO-CONFIRM (do not add a separate `live` allowlist entry)
