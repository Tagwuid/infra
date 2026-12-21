# environments/dev (Z11)

Wires every module of the `tagwuid-dev` project through outputs and variables (rule 4), in the
dependency order of the team plan. Owner: Zeyad. **Applied only by the `terraform-apply`
workflow** (rule 7); never from a laptop.

## What is wired

| Area | Module | Status |
|---|---|---|
| foundation | `project-services`, `network`, `service-accounts`, `secrets`, `artifact-registry` | wired; every GCP module waits for API enablement |
| data (Abdo) | `cloud-sql`, `redis`, `r2`, `cdn` | wired as on `main`; Cloud SQL and Redis wait for the private service access peering through `network_id` |
| tasks (Abdo) | `cloud-tasks` (A5) | commented placeholder in `main.tf` until the module exists |
| compute (Hager) | `cloud-run-service` x4: `ml` -> `worker` -> `api`, `live` -> `api` | `compute.tf`, commented until H2 (PR #59) merges; validated against the H2 branch |
| monitoring (Abdo) | `dashboards-alerts`, `budget` | not started (A6, A7) |

The WIF pool name for the `sa-ci` binding is read from the bootstrap state
(`terraform_remote_state`, prefix `bootstrap/wif`), so no ID is copied by hand.

## Inputs in CI

The workflows pass everything as `TF_VAR_*`; there is no tfvars file in CI.

| Variable | Source |
|---|---|
| `project_id` | GitHub variable `GCP_PROJECT_ID` |
| `state_bucket` | GitHub variable `TF_STATE_BUCKET` (also `-backend-config=bucket=...`) |
| `cloudflare_account_id`, `cdn_zone_id` | GitHub secrets `CLOUDFLARE_ACCOUNT_ID`, `CLOUDFLARE_ZONE_ID` (sensitive; masked) |
| Cloudflare provider token | Plans: repository secret `CLOUDFLARE_API_TOKEN_READ` (read-only). Apply: `dev` environment secret `CLOUDFLARE_API_TOKEN` (edit) |

Every other variable has a default in `variables.tf`. `terraform.tfvars.example` only holds dummy
values for local validation.

## Local checks (no cloud access)

```sh
terraform init -backend=false
terraform validate
terraform test          # mock providers; nothing is created
```

## Names kept as applied

Cloud SQL `tajweed-dev-postgres`, database `tajweed`, Redis `tajweed-dev-redis`, VPC names with
`-dev-` and the R2 buckets `tagwuid-dev-private-audio` / `tagwuid-dev-public-assets` differ from
plan 6.2. Renaming them replaces stateful resources, so they stay until the team decides
(`docs/decisions/naming-audit.md`).

## First apply

Follow [`docs/operations/first-deploy.md`](../../../docs/operations/first-deploy.md). Cost-bearing
resources: Cloud SQL (always on), Memorystore (always on), and, once enabled, Cloud Run `ml` with an
L4 GPU while it has instances.
