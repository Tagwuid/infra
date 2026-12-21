# Secret names (Z8)

Rule 6.2: a secret is named `UPPER_SNAKE_CASE`, the same as the env var that reads it.
Terraform creates the secret (name, replication `europe-west1`, labels, `prevent_destroy`)
and who may read it. **Values are added outside the repo** (rule 3), except where noted below.

| Secret | Readers (`roles/secretmanager.secretAccessor`) | Value written by | Plan source | Status |
|---|---|---|---|---|
| `DATABASE_URL` | `sa-api`, `sa-worker` | hand (after the DB user exists) | Z8 | confirmed by plan |
| `DB_USERNAME` | `sa-api`, `sa-worker` | hand | cloud-sql README (A2) | **TODO-CONFIRM**: drop if the backend reads only `DATABASE_URL` |
| `DB_PASSWORD` | `sa-api`, `sa-worker` | hand | cloud-sql README (A2) | **TODO-CONFIRM**, same as above |
| `REDIS_AUTH` | `sa-api`, `sa-worker` | redis module (A3) from `auth_string` | Z8, 6.2 example | confirmed. See the finding on state and plan refresh |
| `REDIS_CA` | `sa-api`, `sa-worker` | nobody yet (A3 open item) | Z8 "Redis AUTH + CA" | **TODO-CONFIRM** name |
| `R2_ACCESS_KEY_ID` | `sa-api`, `sa-worker` | hand (scoped R2 token, A4) | Z8 "R2 keys" | name confirmed by plan wording only |
| `R2_SECRET_ACCESS_KEY` | `sa-api`, `sa-worker` | hand | Z8 "R2 keys" | as above |
| `TICKET_SIGNING_KEY` | `sa-api` **only** (validation enforces it) | hand | Z8, 6.2 example | confirmed |
| `SUPABASE_URL` | `sa-api` | hand | Z8 "Supabase keys" (D3) | **TODO-CONFIRM** name and need |
| `SUPABASE_ANON_KEY` | `sa-api` | hand | Z8 "Supabase keys" | **TODO-CONFIRM** |
| `SUPABASE_SERVICE_ROLE_KEY` | `sa-api` | hand | Z8 "Supabase keys" | **TODO-CONFIRM** |
| `PUSH_NOTIFICATION_TOKEN` | `sa-api` | hand | Z8 "push token" (D12) | **TODO-CONFIRM** name and reader (api or worker) |

`sa-ml`, `sa-live`, `sa-task-invoker` and `sa-ci` read no secret. The module validation only
accepts `api` and `worker` as readers. `live` gets the ticket **public** key as the plain
variable `TICKET_PUBLIC_KEY` (not a secret).

The env var names match the secret names: `compute.tf` maps each secret to an env var of the
same name (`secret_env_vars`).

## GitHub (not GCP) secrets and variables

| Name | Kind | Used by |
|---|---|---|
| `CLOUDFLARE_ACCOUNT_ID`, `CLOUDFLARE_ZONE_ID` | repository secrets (masked in logs) | `TF_VAR_cloudflare_account_id`, `TF_VAR_cdn_zone_id` |
| `CLOUDFLARE_API_TOKEN_READ` | repository secret, read-only token | plan jobs |
| `CLOUDFLARE_API_TOKEN` | `dev` Environment secret, edit token | apply job |
| `GCP_PROJECT_ID`, `TF_STATE_BUCKET`, `WIF_PROVIDER`, `TF_PLAN_SA`, `TF_APPLY_SA`, `DEV_APPROVAL_CONFIGURED` | repository variables | all Terraform workflows |
| `DEPLOY_SA` (optional), `HEALTH_PATH_API`, `HEALTH_PATH_LIVE`, `GCP_REGION` (optional) | repository variables | deploy workflow (TODO-CONFIRM values) |

## Changes from `main`

`main` (PR #53) created `tajweed-dev-*` secrets. Z8 replaces them with the names above
(destroy + create: values must be added again). Because the old addresses leave the
configuration, `prevent_destroy` does not block their removal. Check the plan.
