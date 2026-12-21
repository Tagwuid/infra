# service-accounts (Z7)

The six Tagwuid service accounts and the IAM that is not owned by another module. Owner: Zeyad.

| Logical | Account ID | Granted here | Granted elsewhere |
|---|---|---|---|
| `api` | `sa-api` | `roles/cloudsql.client` (project), `roles/cloudtasks.enqueuer` (project, toggle), `roles/iam.serviceAccountUser` on `sa-task-invoker` only | secret access per secret (Z8) |
| `worker` | `sa-worker` | `roles/cloudsql.client` (project) | secret access (Z8); `run.invoker` on `ml` (H2) |
| `ml` | `sa-ml1` | nothing | nothing (D9: no DB, Redis, R2 or secret access) |
| `live` | `sa-live` | nothing | nothing (rule 10) |
| `task_invoker` | `sa-task-invoker` | nothing | `run.invoker` on `worker` (H2) |
| `ci` | `sa-ci1` | `workloadIdentityUser` for `Tagwuid/backend` and `Tagwuid/ai` | `artifactregistry.writer` on the `containers` repository (Z9) |

- **Account IDs**: GCP requires 6-30 characters, so the plan's `sa-ml` and `sa-ci` are created as
  `sa-ml1` and `sa-ci1` (display names stay `sa-ml`, `sa-ci`). See
  `docs/decisions/service-account-ids.md`. **Never hardcode an email: use the outputs.**
- **Cloud Run logging**: container stdout/stderr reaches Cloud Logging without any role on the
  runtime account, so `ml` and `live` really have zero roles. Add `roles/logging.logWriter` /
  `roles/monitoring.metricWriter` only if an app calls those APIs directly (decision first).
- **Cloud SQL**: `roles/cloudsql.client` is needed for the `/cloudsql` connector mount that
  `cloud-run-service` creates. Login itself uses the database user, not IAM.
- **Cloud Tasks**: `sa-api` enqueues and attaches an OIDC token for `sa-task-invoker`, which needs
  `actAs` on that one account. When the `cloud-tasks` module (A5) grants `cloudtasks.enqueuer` on
  the queue, set `grant_project_level_enqueuer = false` so the permission has one owner.
- The Terraform apply identity may only grant `cloudsql.client` and `cloudtasks.enqueuer` at
  project level (condition in `bootstrap/wif`); any new project role here must be added there too.

## Inputs

| Name | Type | Default | Description |
|---|---|---|---|
| `project_id` | `string` | - | `tagwuid-<env>` (optional D2 suffix) |
| `grant_project_level_enqueuer` | `bool` | `true` | project-level enqueuer for `sa-api` |
| `github_wif_pool_name` | `string` | `null` | `pool_name` output of `bootstrap/wif`; null skips the `sa-ci` binding |
| `github_org` | `string` | `Tagwuid` | org of the image repositories |
| `ci_repositories` | `list(string)` | `["backend","ai"]` | validated: only `backend`, `ai` |

## Outputs

`api_email`, `worker_email`, `ml_email`, `live_email`, `task_invoker_email`, `ci_email`,
`service_account_emails` (map), `service_account_members` (map of `serviceAccount:` strings).
`api_email` and `worker_email` keep the interface the module had on `main`.

## Migration from main

`main` created `tajweed-api` and `tajweed-worker` as `google_service_account.api` / `.worker`. If
those were applied, the first plan shows them **destroyed** and `sa-api` / `sa-worker`
**created**, together with their secret bindings. Nothing else uses them yet, so this is safe in
dev, but it must be read in the plan.
