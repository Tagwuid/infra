# Audit of the Zeyad tasks Z1–Z12 (and findings in other modules)

Date: 2026-12-20. Base: `main` at c3c522a. Nothing was applied, planned against GCP or changed in
the cloud. Every result below comes from local commands. Other owners' modules were read, not changed.

## 1. How it was checked

All Zeyad branches plus Hager's H2 (PR #59) were merged into a local throwaway branch, with
`compute.tf` uncommented and dummy values. The branch was not pushed. On it, and on each task branch:

| Check | Command | Result |
|---|---|---|
| Format | `terraform fmt -check -recursive` | clean |
| Validate | `terraform init -backend=false` + `terraform validate` in each of the 20 directories (modules incl. H2, examples, bootstrap, environments) | 20/20 valid |
| Tests | `terraform test` (mock providers) in 8 directories | 35 runs, 0 failures, including `environments/dev` with the H2 wiring enabled |
| Lint | `tflint --recursive` (terraform recommended preset + google ruleset 0.41.0) | 0 issues after fixes |
| Misconfig | `trivy config` 0.77.0 | 0 HIGH/CRITICAL; MEDIUM/LOW in section 5 |
| Secrets | `gitleaks git` (full history, all refs) + `gitleaks dir` | no leaks |
| Workflows | `actionlint` 1.7.12, `yamllint` 1.37.1 | clean |
| Scripts | `shellcheck` 0.12.0 | clean |
| Conventions | `scripts/check-naming.sh` (strict) | 0 FAIL; 5 WARN, all in other owners' `versions.tf` |
| Lock files | `terraform init -lockfile=readonly` | linux_amd64, darwin_arm64, darwin_amd64, windows_amd64 hashes present |

Terraform 1.17.3 (`.terraform-version`), google 8.12.0, cloudflare 5.30.0, random 3.9.1.
Every GitHub Action is pinned to a full commit SHA, checked against the tag with the GitHub API.
Linters are downloaded in CI with SHA-256 checks.

The test suites cover: no primitive roles; `sa-ml1`/`sa-live` with no data or secret roles;
state bucket versioning and public-access prevention; WIF `attribute_condition` limited to
org `Tagwuid` and repos `infra`/`backend`/`ai`; `sa-terraform-apply` only for
`infra` + `main` + Environment `dev`; `sa-terraform-plan` with no write role and no secret
access; subnet CIDR validation; labels `app`/`env`/`component`/`managed_by`.

## 2. Defects found in the earlier branches and fixed

| Task | Defect | Fix |
|---|---|---|
| Z5 | IAM Conditions on `attribute.*` (the API rejects them) | restrictions moved to `attribute_condition` and a computed `attribute.terraform_apply` |
| Z5 | plan identity had `roles/viewer`; `storage.admin`, `logging.admin`, `securityAdmin` on apply | read-only predefined roles for plan; apply roles mapped one-to-one to resource types; `projectIamAdmin` limited by condition |
| Z5 | plan identity usable from `backend`/`ai` | plan identity bound to `infra` only (state contains secrets) |
| Z5/Z7 | `sa-ci` created in both stacks; hardcoded account IDs | `sa-ci1` only in Z7, pool name read from `bootstrap/wif` remote state |
| Z2 | README asked for `-migrate-state` without a backend block; non-6.2 bucket name | `backend "gcs"` (partial) + documented migration; `<project-id>-tfstate` |
| Z1 | output built from the input variable | output built from the resources |
| Z4 | `terraform_version_file` is not a setup-terraform input (version silently ignored) | version read from `.terraform-version` |
| Z4 | `rhysd/actionlint@<sha>` has no action.yml; gitleaks-action needs a paid licence for orgs | pinned binaries with SHA-256 checks |
| Z4 | `secrets['terraform-dev']` (invalid secret name); plan used placeholder tfvars; top-level permissions not `{}`; `${{ }}` inside `run:`; tflint without `--init`/config | rewritten |
| Z10 | uploaded plan files as artifacts (public repo; plan files contain state values) | no artifacts; the apply job re-plans and compares a change digest |
| Z12 | `setup-gcloud` pinned to a SHA that does not exist; hardcoded project | real v3.0.1 SHA; project from a variable |
| Z7 | hardcoded task-invoker ID; no `cloudsql.client` | fixed |
| Z11 | `live_url` as an input variable | comes from `module.live.uri` (`compute.tf`) |
| Z11 (`main`, #58) | `environments/dev/.terraform.lock.hcl` has one hash per provider (Windows only), so the Linux CI runner rejects it under `-lockfile=readonly` (seen on the first real CI run, PR #68) | lock file for linux_amd64, darwin_arm64, darwin_amd64, windows_amd64 |
| Z3 | README still described Modal and Supabase DB (D11); no LF rule for scripts | README rewritten; `.gitattributes` `eol=lf` |

## 3. Findings in other owners' code (not changed; for the owner)

| ID | Where | Problem | Proposed fix |
|---|---|---|---|
| F-A3-1 | `terraform/modules/data/redis/main.tf:21-23` | Writes `REDIS_AUTH` from `auth_string`, so the AUTH string is in state. Refreshing the instance calls `getAuthString` (only in `roles/redis.admin`), and refreshing the version calls `secretmanager.versions.access`. **The read-only plan identity cannot refresh Redis once it exists**, so PR plans fail. | Team decision Q2 (section 6) |
| F-A3-2 | `terraform/modules/data/redis/outputs.tf:11-13` | `REDIS_CA` is never written (A3 asks for AUTH + CA); TLS (`SERVER_AUTHENTICATION`) is on | Write `server_ca_certs[0].cert` to `REDIS_CA` (input `ca_secret_id` = Z8 `redis_ca_secret_id`), or document a manual step |
| F-A3-3 | `terraform/modules/data/redis/README.md` | Describes a `REDIS_7_2` default and an `auth_string` output that do not exist | Update |
| F-A2-1 | `terraform/modules/data/cloud-sql/main.tf:1-6` | Name `tajweed-dev-postgres-<random>`; database `tajweed` (6.2: `db`, `tagwuid`) | See naming-audit.md, category (c) |
| F-A2-2 | `terraform/modules/data/cloud-sql/main.tf` | No `user_labels` (6.2 labels on every resource); no `project` argument | Add `user_labels`, `project` |
| F-A2-3 | `docs/decisions/cloud-sql.md` | Dev Cloud SQL was applied from a laptop with local state (rule 7) | Team decision Q1 |
| F-A4-1 | `terraform/modules/data/r2/main.tf` | No bucket-scoped R2 credentials (A4); the `R2_*` values must be created by hand | Document the token scope, or manage the token |
| F-ALL-1 | `terraform/modules/data/{cdn,cloud-sql,r2,redis}/versions.tf:2,7`, `terraform/modules/compute/cloud-run-service/versions.tf:2,7` | `>=` / `~>` constraints instead of exact pins (6.2) | `required_version = "= 1.17.3"` and exact provider versions |
| F-H2-1 | `terraform/modules/compute/cloud-run-service/main.tf:136-142` | `traffic` is managed and only the image is ignored, so any manual traffic pin is reset by the next apply | Fine with the Z12 design (it always ends at 100% latest); document "no manual traffic changes" |
| F-SCRIPT-1 | branch `feat/z-pin-terraform-versions` (earlier agent) | Edits Abdo's `versions.tf` (not Zeyad's files) | Not opened as a PR. Abdo can reuse the diff |

## 4. Interfaces

See naming-audit.md. Every output a consumer uses keeps its name and value. Abdo's modules are
called with the same module names, so migrated state maps onto the same addresses.

## 5. Accepted risks (trivy MEDIUM/LOW on Zeyad paths)

| Finding | Resource | Why accepted (dev) |
|---|---|---|
| GCP-0066 CMEK | state bucket | Google-managed encryption; CMEK adds a KMS key, cost and a recovery dependency |
| GCP-0077 access logging | state bucket | use Cloud Audit Logs data-access logs if needed |
| GCP-0029 / GCP-0076 flow logs | subnet | cost; enable for prod or when debugging |

Cloud SQL logging flags (GCP-0014/0016/0020/0022/0025/0021) are A2 findings for Abdo.

## 6. Open questions (stop-and-ask)

- **Q1** Earlier laptop apply: migrate that local state into `environments/dev` in the bucket,
  or delete and recreate dev? Recreating also turns every (c) rename into (a).
- **Q2** Plan identity and Redis: (i) custom role with `redis.instances.getAuthString` plus
  `secretAccessor` on `REDIS_AUTH` only. The AUTH string is already in the state that the
  plan identity reads, so this adds no exposure. (ii) PR plans with `-refresh=false` (no drift
  detection in PRs; the apply job still refreshes). (iii) Abdo stops managing AUTH in
  Terraform. Recommended: (i).
- **Q3** Service account IDs `sa-ml1`/`sa-ci1` (service-account-ids.md).
- **Q4** `DATABASE_URL` only, or also `DB_USERNAME`/`DB_PASSWORD`? Supabase, push and `REDIS_CA` names (secret-names.md).
- **Q5** R2 bucket names: keep the applied ones (plan update) or rename.
- **Q6** Deploy identity: reuse `sa-terraform-apply` (current draft) or a separate `sa-deploy`.
- **Q7** CODEOWNERS handles (evidence suggests `zeyadbilal`, `Hagar-Mohamed-0`, `Abdulrhman418`), health paths for `api`/`live` (H8/H11).

## 7. Not verified

- No real plan or apply (no GCP access by design). WIF exchange, IAM propagation, API enablement
  timing, GPU quota and the deploy workflow are untested against real services.
- The CI workflows were linted, not run. Their first real run is on the PR that adds them.
