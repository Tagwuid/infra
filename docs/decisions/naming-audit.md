# Naming and Convention Audit

Status: read-only review of `main` at `c3c522a` (PRs #51–#58 merged). Teammate-owned modules are not renamed here.

| Category | file:line | Found | Expected | Severity | Owner | Stateful replacement | Recommendation | Decision |
|---|---|---|---|---|---|---|---|---|
| Service accounts | `terraform/modules/foundation/service-accounts/main.tf:3` | `tajweed-api` | `sa-api` | HIGH | Zeyad/Abdo follow-up | NO | Keep `main`'s implementation only until follow-up; rename account to plan name | (a) teammate renames now |
| Service accounts | `terraform/modules/foundation/service-accounts/main.tf:10` | `tajweed-worker` | `sa-worker` | HIGH | Zeyad/Abdo follow-up | NO | Rename account in follow-up | (a) teammate renames now |
| Missing service accounts | `terraform/modules/foundation/service-accounts/main.tf` | only api + worker | api, worker, ml, live, task-invoker, ci | BLOCKING | Zeyad/Abdo follow-up | NO | Add missing identities and bindings | (a) teammate fixes now |
| Secrets | `terraform/modules/foundation/secrets/variables.tf:11` | DB password/user secret variables | `DATABASE_URL`, `REDIS_AUTH`, `TICKET_SIGNING_KEY`, R2/Supabase/push names | BLOCKING | Zeyad/Abdo follow-up | NO | Replace/add exact UPPER_SNAKE names | (a) teammate fixes now |
| Secrets | `terraform/environments/dev/variables.tf:48-75` | `tajweed-dev-*` secret IDs | Plan names such as `DATABASE_URL`, `REDIS_AUTH`, `R2_ACCESS_KEY_ID`, `R2_SECRET_ACCESS_KEY` | HIGH | Zeyad/Abdo follow-up | NO | Align secret names; do not touch values | (a) teammate fixes now |
| Network | `terraform/environments/dev/variables.tf:18-23` | `tagwuid-dev-vpc`, `tagwuid-dev-subnet` | in-project names should omit env (`tagwuid-vpc`, `tagwuid-subnet`) | MEDIUM | Zeyad/Abdo follow-up | NO | Adopt plan naming if before resources exist | (a) teammate renames now |
| Cloud SQL | `terraform/environments/dev/variables.tf:45` | `tajweed-dev-postgres` | `db` | HIGH | Abdo | YES | Do not rename now; record decision or rename later with migration/replacement plan | (c) rename later |
| Database | `terraform/environments/dev/variables.tf:44` | `tajweed` | `tagwuid` | HIGH | Abdo | YES | Database name may require recreation; defer and record | (c) rename later |
| Redis | `terraform/environments/dev/variables.tf:49` | `tajweed-dev-redis` | `cache` | HIGH | Abdo | YES | Do not rename now; schedule recreation decision | (c) rename later |
| R2 | `terraform/environments/dev/dev.tfvars.example:12-13` / external `dev.tfvars` | `private-audio`, `public-assets` | plan examples `recordings`, `public` | HIGH | Abdo/team decision | YES | Keep existing names and update plan as approved team decision unless team accepts destructive rename | (b) keep name and update plan |
| GCP labels | `terraform/modules/data/redis/main.tf` | `environment=dev`, `managed_by=terraform` | `app=tagwuid`, `env=dev`, `component=<...>`, `managed_by=terraform` | MEDIUM | Abdo | NO | Add missing required labels in teammate follow-up | (a) teammate fixes now |
| Terraform version | all module `versions.tf` | providers and Terraform constraints vary; versions not exact | `.terraform-version=1.17.3` and `required_version="= 1.17.3"` everywhere | HIGH | Zeyad | NO | Pin once after compatibility review | (a) Zeyad fixes now |
| Lock files | repository | only `terraform/environments/dev/.terraform.lock.hcl` | lock file committed and provider selections include linux_amd64, darwin_arm64, darwin_amd64 | HIGH | Zeyad/Abdo | NO | Generate and commit locks in Zeyad shared PR; do not hide teammate changes | (a) Zeyad fixes now |
| Missing modules | repository | no project-services, artifact-registry, bootstrap, WIF, tasks module | folders required by plan | MEDIUM | Zeyad/Abdo | NO | Create Zeyad/Abdo folders in owner branches | (a) owner adds now |
| Interfaces | `terraform/environments/dev/main.tf:32-44` | `name`, `db_name` instead of promised `connection_name` output | `connection_name`, `network_id`, `subnet_id`, `host`, `port`, `queue_id`, secret refs | MEDIUM | Abdo/Zeyad | NO | Verify each interface; do not rename Hager/Abdo modules without announcement | (a) owners align interfaces |
| Environment backend | `terraform/environments/dev/providers.tf` | no GCS backend | GCS backend with prefix `dev` | BLOCKING | Zeyad | NO | Add backend block in Z11 follow-up | (a) Zeyad fixes now |
| Environment wiring order | `terraform/environments/dev/main.tf` | secrets/SA/network order not plan dependency order; no task/compute hooks | network -> SAs -> secrets -> SQL/Redis -> tasks/compute | MEDIUM | Zeyad | NO | Rewire in Z11 follow-up without duplicating resources | (a) Zeyad fixes now |
| GitHub workflows | `.github/workflows` | folder absent | kebab-case terraform/deploy workflows | MEDIUM | Zeyad | NO | Add Z4/Z10/Z12 workflows | (a) Zeyad fixes now |
| CODEOWNERS | `.github/CODEOWNERS` | absent before this change | placeholders until handles confirmed | MEDIUM | Zeyad | NO | Use TODO placeholders now | (a) Zeyad fixes now |
| Image names/tags | repository | no deploy/image references yet | repo `containers`; images `backend`, `ai`, `live`; short SHA, never `latest` | MEDIUM | Zeyad/Hager | NO | Enforce in Z4 naming check and Z12 workflow | (a) owners enforce now |
| GCP service-account IDs | `terraform/modules/foundation/service-accounts/main.tf` | `sa-ml` / `sa-ci` are 5 characters | GCP account_id minimum is 6; logical display names remain `sa-ml` and `sa-ci` | MEDIUM | Zeyad | NO | Use GCP account IDs `sa-ml1` and `sa-ci1`; keep plan logical names | (a) Zeyad follow-up |
| Lock platforms | existing module lock files | provider hashes do not explicitly list all three required platforms | linux_amd64, darwin_arm64, darwin_amd64 coverage required | HIGH | Zeyad/Abdo | NO | Generate locks on each platform or verify provider hashes in CI | (a) Zeyad fixes now |
| tfvars identifiers | `terraform/environments/dev/dev.tfvars.example` | example contains placeholder account/zone values only | real identifiers must come from GitHub Environment variables in CI | MEDIUM | Zeyad/team | NO | External real `dev.tfvars` is not tracked; move real IDs to TF_VAR_* if present | (b) keep placeholders and document environment variables |

## Final follow-up status

Audit updated for `main` at `c3c522a` and Hager branch `feat/H2-cloud-run-service`. Hager's generic module is in scope as an interface consumer; no Hager resource names or interfaces were changed.

| Hager/Abdo finding | Evidence | Severity | Stateful risk | Action |
|---|---|---|---|---|
| Hager compute module | `terraform/modules/compute/cloud-run-service/main.tf` | MEDIUM | NO | Keep module interface; Z11 must wire four instances only after H3-H6 contracts exist. |
| Cloud SQL database/name | Z11 passes `tajweed` and `tajweed-dev-postgres` defaults | HIGH | YES | Abdo-owned; defer rename and migration/replacement decision. |
| Redis name | Z11 passes `tajweed-dev-redis`; Abdo module owns `cache` intent | HIGH | YES | Abdo-owned; defer rename. |
| R2 names | Existing private/public bucket names differ from plan examples | HIGH | YES | Keep existing names unless team approves migration/replacement. |
| Hager latest image rule | H2 must ignore later image changes; Z12 deploys explicit immutable SHA and must not use `latest` | HIGH | NO | Retain and verify in Hager follow-up. |

## Summary

- Zeyad/Abdo follow-up: review and fix clear Z6/Z7/Z8/Z11 defects without rewriting teammates' modules from this branch.
- Abdo-owned Cloud SQL, Redis, and R2 mismatches are documented and not renamed in place.
- **HIGH-risk stateful renames:** Cloud SQL instance `tajweed-dev-postgres`/database `tajweed`, Redis `tajweed-dev-redis`, and R2 bucket names. Rename later only with a team decision and data migration/replacement plan.
- Known external `dev.tfvars` bucket and CDN identifiers are not copied into this file or any repository file.

## TODO-CONFIRM

- Real GitHub handles for Zeyad, Hager, and Abdo.
- Health endpoint paths for API, worker, ML, and live.
- Whether `Tagwuid/live` exists separately or live code is exclusively in `Tagwuid/ai`.
- Whether to keep Abdo's R2 names or formally update the plan with a decision.
