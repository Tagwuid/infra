# Naming and interface audit against team plan 6.2

Date: 2026-12-20. Compared against `main` (c3c522a), Zeyad's branches Z1–Z12 and Hager's open H2 branch.

Categories:
- **(a)** safe to rename now: nothing depends on it, or it is not applied yet
- **(b)** keep the code and update the plan
- **(c)** rename later: stateful, a rename replaces a resource with data

If the team decides to **recreate** dev instead of migrating the earlier laptop state (open
question Q1 in final-audit.md), every (c) item becomes (a) for free. Decide Q1 first.

## Zeyad

| Thing | Plan 6.2 | Now | Cat. | Action / risk |
|---|---|---|---|---|
| Service accounts api/worker | `sa-api`, `sa-worker` | `main`: `tajweed-api`, `tajweed-worker` | (a) | done in Z7 (replaces two unused accounts) |
| Service accounts ml/ci | `sa-ml`, `sa-ci` | `sa-ml1`, `sa-ci1` | (b) | plan example is invalid (< 6 chars), see service-account-ids.md |
| Secrets | `UPPER_SNAKE`, same as env var | `main`: `tajweed-dev-*` | (a) | done in Z8; values must be re-added |
| VPC | no env in names inside a project | `tagwuid-dev-vpc` | (c) **HIGH** | Cloud SQL and Redis attach to it; a rename recreates both |
| Subnet | same | `tagwuid-dev-subnet` | (c) **HIGH** | same as above |
| Private services range | same | `tagwuid-dev-private-services` | (c) **HIGH** | the peering and every private IP depend on it |
| State bucket | `<project-id>-tfstate` | same | ok | Z2 (the old branch used another name) |
| Artifact Registry | repo `containers`; images `backend`, `ai`, `live` | same | ok | Z9 |
| WIF pool/provider | not in 6.2 | `tagwuid-github` / `github` | (b) | add to 6.2 |
| Labels | `app`, `env`, `component`, `managed_by` on every resource | all Zeyad resources (provider `default_labels` + module labels) | ok | tested |
| Workflow files | kebab-case | `terraform-pr`, `reusable-terraform`, `terraform-apply`, `deploy` | ok | |
| GitHub Environments | `dev` / `prod` | `dev` only | ok | the earlier `dev-plan` idea was dropped |
| Branches | `feat/<issue>-<slug>` | earlier agent pushed `feat/z*-...` | (a) | PRs are opened from `feat/<issue>-...` branches |
| Terraform pins | exact | `= 1.17.3`, exact providers, 4-platform lock files | ok | |

## Abdo (read-only for Zeyad; owner decides)

| Thing | Plan 6.2 | Now | Cat. | Risk |
|---|---|---|---|---|
| Cloud SQL instance | `db` | `tajweed-dev-postgres-<random hex>` | (c) **HIGH** | already applied (cloud-sql.md); a rename means a new instance and a data copy |
| Database | `tagwuid` | `tajweed` | (c) **HIGH** | data |
| Redis | `cache` | `tajweed-dev-redis` | (c) MEDIUM | cache data is lost and the AUTH string changes |
| R2 private bucket | `tagwuid-dev-recordings` | `tagwuid-dev-private-audio` | (c) MEDIUM, (a) if empty | objects must be copied |
| R2 public bucket | `tagwuid-dev-public` | `tagwuid-dev-public-assets` | (c) MEDIUM, (a) if empty | CDN domain points to it |
| Prefix | `tagwuid` | `tajweed` in A2/A3 names | (c) | as above |
| Labels on Cloud SQL | required | no `user_labels` | (a) | in place, no replacement |
| `versions.tf` pins | exact | `>= 1.3.0`, `>= 5.0.0`, `~> 5.0` | (a) | none |

## Hager (H2, open PR #59)

| Thing | Plan 6.2 | Now | Cat. | Risk |
|---|---|---|---|---|
| Service names | `api`, `worker`, `ml`, `live` | set by the caller (`compute.tf` uses these) | ok | |
| Labels | required | required by a variable validation | ok | |
| `versions.tf` pins | exact | `>= 1.5.0`; google `>= 6.30.0, < 9.0.0` | (a) | none |

## Interfaces

- **Abdo's consumers keep working.** `environments/dev` uses the module names `cloud_sql`,
  `redis`, `r2` and `cdn`. The only Z8 output Abdo uses, `redis_auth_secret_id`, keeps its
  name (it now points to `REDIS_AUTH`).
- Every output on `main` that a consumer uses still exists, with the same value
  (`network_id`, `subnet_id`, `api_email`, `worker_email`, the five `*_secret_id` outputs).
  Z6–Z9 only add outputs. `network_id` still waits for the private-services peering.
- The H2 inputs used by `compute.tf` were checked with `terraform validate` and mock-provider
  tests on a local merge of every branch plus H2 (not pushed).
