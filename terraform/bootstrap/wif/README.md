# bootstrap/wif (Z5)

GitHub Actions -> Google Cloud through Workload Identity Federation. No JSON keys. Owner: Zeyad.

This is the second and last stack applied from a laptop (after `bootstrap/state-bucket`). Commands:
[`docs/operations/bootstrap.md`](../../../docs/operations/bootstrap.md). Decision record:
[`docs/decisions/wif.md`](../../../docs/decisions/wif.md).

## What it creates

| Resource | Purpose |
|---|---|
| Pool `tagwuid-github`, provider `github` | Accepts tokens only from `Tagwuid/{infra,backend,ai}` (org name **and** numeric org ID) |
| `sa-terraform-plan` | Read-only plan/refresh; impersonable by any `Tagwuid/infra` workflow run (PRs and main) |
| `sa-terraform-apply` | Applies; impersonable only when repo = `Tagwuid/infra`, ref = `refs/heads/main` and the job runs in GitHub Environment `dev` |
| State bucket IAM | plan: `storage.objectViewer`; apply: `storage.objectAdmin` (bucket-level only) |

`sa-ci` (image push from `backend`/`ai`) is created and bound by the service-accounts module (Z7)
from the `pool_name` output, so every service account has exactly one owner.

## How the restrictions work

IAM Conditions cannot read token attributes, so all checks live in the provider:

- `attribute_condition` rejects any token whose `repository_owner`, `repository_owner_id` or
  `repository` is not on the allow list.
- `attribute.terraform_apply` is computed per token: `allowed` only for
  `Tagwuid/infra` + `refs/heads/main` + a `sub` ending in `:environment:dev`. The apply binding
  matches `principalSet://.../attribute.terraform_apply/allowed`. Only `sub` and `ref`, which
  GitHub always sends, are read, so tokens without an environment still map cleanly.

The repository uses GitHub's immutable subject format
(`repo:Tagwuid@<org-id>/infra@<repo-id>:...`); the `endsWith` check works with both formats.
`google.subject` is limited to 127 characters, so keep branch names that push images short.

## Roles

`sa-terraform-plan`: `browser`, `serviceusage.serviceUsageViewer`, `compute.networkViewer`,
`servicenetworking.viewer`, `iam.serviceAccountViewer`, `iam.securityReviewer`,
`secretmanager.viewer`, `artifactregistry.reader`, `cloudsql.viewer`, `redis.viewer`, plus the
custom role `terraformPlanRedisAuth` (`redis.instances.getAuthString` only). `environments/dev` also
grants it `secretmanager.secretAccessor` on `REDIS_AUTH` only. It cannot write or read any other
secret. Plans run with `-lock=false` because the identity cannot write the
state lock object.

`sa-terraform-apply`: `serviceusage.serviceUsageAdmin`, `compute.networkAdmin`,
`servicenetworking.networksAdmin`, `iam.serviceAccountAdmin`, `secretmanager.admin`,
`artifactregistry.admin`, `cloudsql.admin`, `redis.admin`, plus `resourcemanager.projectIamAdmin`
with a condition that only allows changing `roles/cloudtasks.enqueuer` and `roles/cloudsql.client`.

`enable_pending_module_roles` (default `true`) adds `run.viewer`/`cloudtasks.viewer` for plan, and
`run.admin`, `iam.serviceAccountUser`, `cloudtasks.admin` for apply. Monitoring roles are kept off
by default; set `enable_monitoring_roles = true` to add `monitoring.viewer` for plan and
`monitoring.editor` for apply (A6/A7).

## Inputs

| Name | Default | Description |
|---|---|---|
| `project_id` | - | `tagwuid-<env>` |
| `github_org` / `github_org_id` | `Tagwuid` / `368919551` | organization name and immutable ID |
| `allowed_repositories` | `["infra","backend","ai"]` | repos that may federate at all |
| `terraform_repository` | `infra` | only repo for plan/apply identities |
| `apply_environment` | `dev` | GitHub Environment required for apply |
| `pool_id` / `provider_id` | `tagwuid-github` / `github` | IDs |
| `state_bucket_name` | `null` (`<project_id>-tfstate`) | state bucket |
| `base_plan_roles`, `pending_plan_roles` | see above | validated read-only |
| `base_apply_roles`, `pending_apply_roles` | see above | validated non-primitive |
| `enable_pending_module_roles` | `true` | add Cloud Run and Tasks roles |
| `enable_monitoring_roles` | `false` | add monitoring roles for plan and apply (A6/A7) |
| `grantable_project_roles` | `cloudtasks.enqueuer`, `cloudsql.client` | roles apply may grant |

## Outputs

`provider_name` (GitHub variable `WIF_PROVIDER`), `pool_name` (input of `environments/dev`),
`plan_service_account_email` (`TF_PLAN_SA`), `apply_service_account_email` (`TF_APPLY_SA`).
