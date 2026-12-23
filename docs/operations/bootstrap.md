# Bootstrap: state bucket (Z2) and GitHub WIF (Z5)

These are the **only two Terraform stacks ever applied from a laptop**. Everything else, including
`terraform/environments/dev`, is applied by the `terraform-apply` workflow.

Run the steps in order. Each step ends with a check; do not continue if it fails.
Commands use Git Bash or any POSIX shell. Replace `tagwuid-dev` if D2 forced a suffix.

## 0. Prerequisites

| Need | Why |
|---|---|
| Terraform exactly as in `.terraform-version` (1.17.3), 64-bit | stacks pin `required_version = "= 1.17.3"` |
| `gcloud` CLI, `gh` CLI | auth, checks, GitHub settings |
| Project `tagwuid-dev` exists with billing linked | Terraform never creates the project or touches billing (D2) |
| You (Zeyad, project admin per D2) hold `roles/owner`, or all of: `roles/resourcemanager.projectIamAdmin`, `roles/iam.serviceAccountAdmin`, `roles/iam.workloadIdentityPoolAdmin`, `roles/storage.admin`, `roles/serviceusage.serviceUsageAdmin` | create the bucket, pool, identities and their bindings |
| A GitHub **admin** of `Tagwuid/infra` for step 5 | Environments, variables, secrets and rulesets need admin |

```sh
export PROJECT_ID=tagwuid-dev
export STATE_BUCKET="${PROJECT_ID}-tfstate"

gcloud auth login
gcloud auth application-default login
gcloud config set project "$PROJECT_ID"
gcloud auth application-default set-quota-project "$PROJECT_ID"
```

## 1. Enable the APIs Terraform needs before it can enable APIs

```sh
gcloud services enable serviceusage.googleapis.com cloudresourcemanager.googleapis.com \
  storage.googleapis.com iam.googleapis.com iamcredentials.googleapis.com sts.googleapis.com \
  --project="$PROJECT_ID"
```

Check: `scripts/preflight.sh` (read-only) reports `0 FAIL`. The state bucket line is `INFO` until
step 2. Newly enabled APIs can take a few minutes; re-run preflight if an API shows as missing.

## 2. Z2: state bucket (local state first, then migrate into the bucket)

```sh
cd terraform/bootstrap/state-bucket

# Temporary local backend for the very first apply (git-ignored by *_override.tf).
printf 'terraform {\n  backend "local" {}\n}\n' > local_override.tf

terraform init -lockfile=readonly
terraform plan -var="project_id=$PROJECT_ID" -out=bootstrap.tfplan
# Read the plan: exactly 1 to add (google_storage_bucket.terraform_state), 0 to change, 0 to destroy.
terraform apply bootstrap.tfplan
rm bootstrap.tfplan
```

Check:

```sh
gcloud storage buckets describe "gs://$STATE_BUCKET" \
  --format="value(versioning_enabled,public_access_prevention,uniform_bucket_level_access)"
# Expected: True  enforced  True
```

Move this stack's own state into the bucket:

```sh
rm local_override.tf
terraform init -migrate-state -backend-config="bucket=$STATE_BUCKET"
# Answer "yes" to copy the existing state to the new backend.
terraform plan -var="project_id=$PROJECT_ID"   # must say: No changes.
rm -f terraform.tfstate terraform.tfstate.backup
cd -
```

Check: `gcloud storage ls "gs://$STATE_BUCKET/bootstrap/state-bucket/"` lists `default.tfstate`.

For an already-bootstrapped bucket, apply the saved-plan lifecycle update manually from the
`main` commit after reviewing the change. Live plans expire after 7 days, noncurrent plan versions
after 1 day, and Terraform state objects are unaffected. It matches only objects under `tfplans/`:

```sh
cd terraform/bootstrap/state-bucket
terraform init -lockfile=readonly -backend-config="bucket=$STATE_BUCKET"
terraform plan -var="project_id=$PROJECT_ID" -out=expiry.tfplan
# Review: only the bucket lifecycle configuration should change.
terraform apply expiry.tfplan
rm expiry.tfplan
cd -
```

## 3. Z5: Workload Identity Federation

```sh
cd terraform/bootstrap/wif
terraform init -lockfile=readonly -backend-config="bucket=$STATE_BUCKET"
terraform plan -var="project_id=$PROJECT_ID" -out=bootstrap.tfplan
```

Read the plan before applying. Expect: 1 pool, 1 provider, 2 service accounts
(`sa-terraform-plan`, `sa-terraform-apply`), 2 `workloadIdentityUser` bindings, 2 bucket bindings
and the project roles listed in `terraform/bootstrap/wif/README.md`. There must be **no**
`roles/owner`, `roles/editor` or `roles/viewer`, and no destroy.

```sh
terraform apply bootstrap.tfplan
rm bootstrap.tfplan
terraform output   # provider_name, pool_name, plan/apply service account emails (not secret)
cd -
```

Check:

```sh
gcloud iam workload-identity-pools providers describe github \
  --workload-identity-pool=tagwuid-github --location=global --format="value(attributeCondition)"
# Expected to contain: assertion.repository_owner == 'Tagwuid'
gcloud iam service-accounts get-iam-policy "sa-terraform-apply@${PROJECT_ID}.iam.gserviceaccount.com"
# Expected member: principalSet://.../attribute.terraform_apply/allowed
```

## 4. Existing dev resources (decide before the first CI apply)

`docs/decisions/cloud-sql.md` records that the dev Cloud SQL instance was already applied from a
laptop, with local state, before this workflow existed. CI starts from an **empty** remote state
under the prefix `environments/dev`, so a CI apply would try to create resources that already exist.
Before the first `terraform-apply` run, the person holding that local state must either:

- **migrate it**: in `terraform/environments/dev` on the commit that was applied, run
  `terraform init -migrate-state -backend-config="bucket=$STATE_BUCKET"` (the backend block
  exists from Z11 on). Then review the first CI plan carefully: renamed service accounts and secrets
  show as replace; or
- **remove the old resources** (dev only, after the team agrees), so CI creates them from scratch.

Never import or apply `environments/dev` from a laptop otherwise. See
`docs/operations/first-deploy.md`.

## 5. Configure GitHub (repository admin)

Variables and Environments (dry run first, then `--apply`; the script prints every call):

```sh
export DEV_GCP_PROJECT_ID="$PROJECT_ID"
export DEV_WIF_PROVIDER="$(terraform -chdir=terraform/bootstrap/wif output -raw provider_name)"
export DEV_TF_PLAN_SA="$(terraform -chdir=terraform/bootstrap/wif output -raw plan_service_account_email)"
export DEV_TF_APPLY_SA="$(terraform -chdir=terraform/bootstrap/wif output -raw apply_service_account_email)"
scripts/configure-github.sh            # dry run
scripts/configure-github.sh --apply    # needs a repository admin token
```

The script sets only the `DEV_*` repository variables and creates the `dev` GitHub Environment
with no required reviewers and deployments restricted to `main`. PR jobs do not use a GitHub
Environment. Dev plan runs therefore do not wait for approval; applying still requires a manual
workflow dispatch.

Secrets: type each value at the prompt, never on the command line, so it stays out of shell history:

```sh
gh secret set DEV_CLOUDFLARE_ACCOUNT_ID --repo Tagwuid/infra
gh secret set DEV_CLOUDFLARE_ZONE_ID --repo Tagwuid/infra
gh secret set DEV_CLOUDFLARE_API_TOKEN_READ --repo Tagwuid/infra
gh secret set DEV_CLOUDFLARE_API_TOKEN --repo Tagwuid/infra --env dev
```

The read token needs only *Workers R2 Storage Read* and *Zone Read* (PR jobs have no GitHub
Environment, so it is a repository secret). The dev apply token needs *Workers R2 Storage Edit*,
*Zone Read* and *DNS Edit* (docs/decisions/domain.md). The account and zone IDs are also repository
secrets so PR plans can read them; their names are environment-prefixed to prevent accidental
cross-environment fallback. Production is not configured in this change; future prod secrets must
use separate `PROD_CLOUDFLARE_*` names, even if a value is initially the same.

Check: `gh variable list --repo Tagwuid/infra` shows `DEV_GCP_PROJECT_ID`, `DEV_TF_STATE_BUCKET`,
`DEV_WIF_PROVIDER`, `DEV_TF_PLAN_SA` and `DEV_TF_APPLY_SA`. This API call shows the configured
environment:

```sh
gh api repos/Tagwuid/infra/environments -q '.environments[].name'
```

## 6. Verify end to end

Open a PR, including a docs-only PR. The `terraform-checks` job must report a result; same-repository
PRs also run the read-only dev plan, while fork PRs skip the plan and never receive secrets. Check
that the plan uses the `DEV_*` variables and does not expose secret values.

After merging to `main`, `terraform-apply` creates and saves a plan without an environment approval.
Review its run summary, then manually dispatch `terraform-apply` on `main` with `environment=dev` and
`action=apply`. The workflow downloads only the saved plan for that commit and environment.

## 7. Main branch protection

Require pull requests and require the single `terraform-checks` status check before merge. The
workflow runs on every PR so this check also reports on changes that do not touch Terraform. Keep
strict status checks enabled if the team wants the PR branch to be up to date with `main`; restrict
force pushes and branch deletion according to repository policy. Run
`scripts/configure-github.sh --apply` to configure the `terraform-checks` requirement in the existing
`Protect main` ruleset.

## Failure recovery

| Symptom | Cause and fix |
|---|---|
| `SERVICE_DISABLED` / `has not been used in project` | API not enabled or still propagating: step 1, wait 2-5 minutes, retry |
| `409 ... bucket name already exists` | Bucket names are global. Use the D2-suffixed project ID or `-var=bucket_name=...`, and set the same name in `DEV_TF_STATE_BUCKET` |
| Lost local state before step 2's migration | `terraform import google_storage_bucket.terraform_state "$STATE_BUCKET"` with the local override in place, then migrate |
| `Error acquiring the state lock` | Someone else is running. Never `force-unlock` unless you know that run is dead |
| `409 ... workload identity pool already exists` / `is deleted` | Deleted pools are kept for 30 days: `gcloud iam workload-identity-pools undelete tagwuid-github --location=global`, then `terraform import` |
| `403` in the GitHub auth step | Wrong `DEV_WIF_PROVIDER`/service-account variable, apply job not on `main` or in Environment `dev`, or IAM still propagating (up to 7 minutes) |
| `Permission 'iam.serviceAccounts.getAccessToken' denied` | The token did not match a binding; compare the run's repo/ref/environment with the README of `bootstrap/wif` |
| Org policy blocks `allUsers` (`api`, `live`) or WIF | Ask the org admin for an exception for `tagwuid-dev`; do not work around it |

## Never commit

`*.tfstate*`, `.terraform/`, `*.tfplan`, `local_override.tf`, any `*.tfvars` with real values,
Cloudflare token/account/zone values, service-account keys (none should ever exist).
