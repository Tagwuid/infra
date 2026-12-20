# Z1-Z12 Final Evidence Audit

Audit date: 2026-12-20. Scope: `main` at `c3c522a`, Zeyad task branches, and Hager `feat/H2-cloud-run-service`. This is evidence from repository files, not a real GCP plan or apply.

| Task | Status | Evidence | Remaining gap |
|---|---|---|---|
| Z1 project-services | DONE on branch | `terraform/modules/foundation/project-services/main.tf`, exact pins and mock test | Merge branch; project is not managed by Terraform per constraint. |
| Z2 state bucket | DONE on branch | `terraform/bootstrap/state-bucket/main.tf`, versioning, public access prevention, lifecycle, test | Local apply only; migrate and document bootstrap. |
| Z3 repo foundation | PARTIAL | CODEOWNERS and scripts on branch; runbooks on Z2 branch | Real handles and branch protection require GitHub maintainer setup. |
| Z4 Terraform PR | DONE with fix | `terraform-pr.yml`, `reusable-terraform.yml`; PR comment and WIF permissions scoped | GitHub authentication and variables remain manual. |
| Z5 WIF | DONE on branch | `terraform/bootstrap/wif/main.tf`; Tagwuid org/repository/ref/environment conditions | Manual apply and GitHub variables. Plan/apply role review remains in this audit. |
| Z6 network | DONE on branch/main | VPC, subnet, Private Google Access and private service access | Naming mismatches are stateful and Abdo/Zeyad-owned as documented. |
| Z7 service accounts | DONE on branch; WRONG on main | Branch adds six logical identities and no primitive roles; account IDs `sa-ml1`/`sa-ci1` preserve six-character GCP minimum | Merge Z7 before Z11. |
| Z8 secrets | DONE on branch; PARTIAL on main | Exact containers/IAM on branch; ticket key API-only | Redis CA versioning and secret values need manual follow-up. |
| Z9 artifact registry | DONE on branch | `containers`, immutable tags and CI writer | Merge after Z1/Z5 dependencies. |
| Z10 Terraform apply | DONE with fix | `terraform-apply.yml`; main-only and Environment `dev`, saved-plan apply, one concurrency group | Environment reviewers and WIF variables are manual. |
| Z11 environment wiring | PARTIAL | Network/SA/secrets/data wiring exists; Z11 secret defaults aligned to Z8 | Hager compute calls remain missing and stateful Abdo names must not be renamed blindly. |
| Z12 deploy workflow | PARTIAL/UNTESTED | Manual inputs and rollback; image mapping and retrying no-traffic health check hardened | Hager H2/H8, health paths and live repository answer are missing. |

## Z7 verification

- Required identities are `sa-api`, `sa-worker`, `sa-ml`, `sa-live`, `sa-task-invoker`, `sa-ci`. The Z7 branch uses GCP account IDs `sa-ml1` and `sa-ci1` where the GCP minimum requires six characters, with logical display names still `sa-ml` and `sa-ci`.
- No primitive roles were found in the Z7 branch.
- `sa-ml` and `sa-live` have no data or secret IAM bindings.
- `sa-api` may enqueue tasks and is granted `roles/iam.serviceAccountUser` on `sa-task-invoker` only; invoker bindings are Hager-owned in the compute module.

## Z8 verification

- Containers include `DATABASE_URL`, `DB_USERNAME`, `DB_PASSWORD`, `REDIS_AUTH`, `REDIS_CA`, `TICKET_SIGNING_KEY`, R2 credentials, TODO-confirm Supabase names, and push token.
- Only `sa-api` has `secretAccessor` on `TICKET_SIGNING_KEY`.
- API/worker receive database, Redis, R2, and push/Supabase access where required.
- ML/live have no secret IAM bindings.
- Abdo Redis code exposes CA data but does not populate `REDIS_CA` as a Secret Manager version; this is an external write requirement, not a Z8 container defect.

## Z5 WIF verification

- Plan identity: Tagwuid organization, repos `infra`, `backend`, `ai`, and PR/main refs.
- Apply identity: Tagwuid organization, repo `Tagwuid/infra`, `refs/heads/main`, and WIF attribute `environment=dev`.
- Apply is not impersonable from PRs/forks or other repositories/refs by the provider condition.
- CI identity allowlist is restricted to backend/ai repositories for image push, with `sa-ci1` as the account ID for logical `sa-ci`.

## Cross-module interfaces

- Z11 network outputs are compatible with Abdo SQL/Redis inputs.
- Z11/Abdo service-account and secret outputs exist for the foundation resources.
- Z11 does not instantiate Hager H2; no Hager module calls exist, so `api|worker|ml|live` cannot be wired yet.
- Hager H2 interface: `name`, `location`, `image`, `env_vars`, `secret_env_vars`, `vpc_access`, `cloud_sql_instances`, `gpu`, `invoker_members`, scaling/timeout variables, and outputs `uri`, `latest_ready_revision`, `id`, `name`, `location`.
- No Hager or Abdo interface was changed in Zeyad branches. Stateful naming mismatches remain findings, not edits.

## Z4/Z10/Z12 security review

- Z4 static checks are fork-safe; plan/auth is skipped for forks and missing WIF variables.
- Z4 PR comment now has `pull-requests: write` and reusable plan permissions are job-scoped.
- Z10 apply uses one concurrency group, no cancellation, saved-plan apply, `dev` Environment, and skip guards before WIF.
- Z12 is manual dispatch only, uses immutable SHA tags, no traffic deployment, repeated health checks, and manual rollback. It remains UNTESTED until Hager H2/H8 and a real Cloud Run service exist.

## TODO-CONFIRM

- GitHub handles for CODEOWNERS/branch protection.
- Health paths for API, worker, ML, and live.
- Confirm live code is in `Tagwuid/ai`; do not add `Tagwuid/live` to WIF allowlist until a separate live repo is confirmed.
- R2 plan names versus existing Abdo bucket names.
