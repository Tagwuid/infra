# First deploy of `environments/dev` through GitHub Actions

Prerequisite: `docs/operations/bootstrap.md` is done (state bucket, WIF, GitHub variables, secrets
and Environment `dev`). Nothing below is run from a laptop except the read-only checks
and adding secret values.

## 0. Existing resources from the earlier laptop apply

Part of `main`'s dev environment was applied from a laptop (`docs/decisions/cloud-sql.md`). Before
the first CI apply, either migrate that local state into the bucket under `environments/dev` or
remove those resources (team decision; see bootstrap step 4). Otherwise CI fails with
`409 already exists` on the first resource it tries to create.

If the state is migrated, the first CI plan will show these **expected** replacements because the
code now follows plan 6.2:

| Change | Why | Impact |
|---|---|---|
| `tajweed-api`/`tajweed-worker` -> `sa-api`/`sa-worker` (destroy + create) | rule 6.2 | none yet (no service uses them) |
| `tajweed-dev-*` secrets -> `DATABASE_URL`, `REDIS_AUTH`, ... (destroy + create) | rule 6.2 (secret = env var name) | values must be re-added; the Redis AUTH version is re-written by A3 |
| Secret replication auto -> `europe-west1` | D1 | part of the replacement above |
| New labels on network ranges, `deletion_policy` on the peering | Z6 | in-place |

Anything else marked `-/+` or `destroy`, above all `module.cloud_sql`, `module.redis` or `module.r2`,
is **not** expected: stop and investigate.

## 1. Stages

Each stage is one PR (or the existing task PRs in this order). Merging a PR triggers
`terraform-apply`, which plans the `main` commit and saves the plan without an environment approval.
Review its run summary, then manually dispatch `terraform-apply` on `main` with `environment=dev` and
`action=apply`. The `dev` Environment and WIF restriction scope the apply identity to `main`.

| Stage | Merges | Creates | Inspect in the plan |
|---|---|---|---|
| 1 foundation | Z1 (+ Z11 wiring of it) | API enablement | only `google_project_service`; no destroy |
| 2 network/identity/registry/secrets | Z6, Z7, Z8, Z9 via Z11 | VPC, ranges, peering, 6 SAs, secret containers, registry | IAM: only the roles in `docs/decisions/iam-matrix.md`; no `allUsers`; no primitive roles |
| 3 data | (Abdo's modules, already on main) | Cloud SQL, Redis, R2, CDN | **cost**; replacements of stateful resources = stop |
| 4 tasks | A5 | queue | enqueue IAM (then set `grant_project_level_enqueuer = false`) |
| 5 compute | H2 + uncomment `compute.tf` | 4 Cloud Run services | `allUsers` only on `api` and `live`; GPU only on `ml`; min instances 0 |
| 6 monitoring | A6, A7 | dashboards, alerts, budget | notification channels |

Before stage 5, re-apply `bootstrap/wif` with `enable_pending_module_roles = true` (laptop,
bootstrap only) so the apply identity can manage Cloud Run and act as the runtime accounts.

## 2. What to look for in every plan

- `must be replaced` / `-/+` / `destroy`: stop unless listed as expected above.
- IAM: `google_*_iam_member` additions; `allUsers` or `allAuthenticatedUsers` only on Cloud Run
  `api`/`live` (rule 10).
- Public access: R2 custom domain only for the public bucket.
- Cost: `google_sql_database_instance`, `google_redis_instance`, Cloud Run `min_instance_count > 0`,
  `nvidia.com/gpu`.

## 3. Add secret values (after stage 2, before stage 5)

Secret containers exist after stage 2. Add values by hand; never through Terraform or the repo:

```sh
for s in DATABASE_URL R2_ACCESS_KEY_ID R2_SECRET_ACCESS_KEY TICKET_SIGNING_KEY \
         SUPABASE_URL SUPABASE_ANON_KEY SUPABASE_SERVICE_ROLE_KEY PUSH_NOTIFICATION_TOKEN; do
  echo "Value for $s (Ctrl-D to finish):"
  gcloud secrets versions add "$s" --project=tagwuid-dev --data-file=-
done
gcloud secrets versions list DATABASE_URL --project=tagwuid-dev   # check without printing
```

`REDIS_AUTH` is written by the redis module. `REDIS_CA` is not written by anyone yet (open A3 item).
`DATABASE_URL` needs the DB user, created once by hand (cloud-sql README).
`api` and `worker` fail to start if a referenced secret has no version (Z8: add values before H3/H4).

## 4. Real-world failures and what to do

| Failure | What to do |
|---|---|
| `SERVICE_DISABLED` right after stage 1 | API propagation; re-run the workflow after 5 minutes |
| `Permission denied` on new IAM | IAM propagation (up to 7 minutes); re-run |
| Cloud SQL `failed to create ... servicenetworking` | the peering is not ready; it is ordered through `network_id`, re-run once |
| `Address range exhausted` for Direct VPC egress | widen `subnet_cidr` (cannot shrink later) or lower `max_instances` |
| Cloud Run GPU `quota` / `not available` | quota is granted on first deploy (3 L4 with zonal redundancy off); otherwise request quota or use the D1 fallback `europe-west4` |
| `constraints/iam.allowedPolicyMemberDomains` blocks `allUsers` | org policy exception needed for `api`/`live` (rule 10); do not work around it |
| `prevent_destroy` error on a secret | someone renamed/removed a secret; restore it or follow the secrets README |
| Bucket `already exists` (R2/GCS) | names are global: pick another name through a PR |

## 5. `prevent_destroy` caveats

The state bucket and all secret containers have `prevent_destroy`. Any plan that would delete them
fails on purpose. Cloud SQL deletion protection is **off** in dev (A1 decision); prod must turn it on.
