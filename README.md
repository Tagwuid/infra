# infra

Terraform and deployment automation for Tagwuid.

- **Google Cloud** (`tagwuid-dev` now, `tagwuid-prod` later, region `europe-west1`): VPC, service
  accounts, Secret Manager, Artifact Registry, Cloud SQL (PostgreSQL), Memorystore Redis, Cloud Tasks
  and four Cloud Run services (`api`, `worker`, `ml` on GPU, `live`).
- **Cloudflare R2** for object storage, with a CDN custom domain for the public bucket.
- **Supabase Auth** stays the identity provider for the MVP (decision D3). The application database
  is Cloud SQL, not Supabase. Modal is no longer used: ML runs on Cloud Run GPU.
- The `live` service code lives in the `ai` repository (decision D6) and is deployed from here.

## Layout

| Path | Owner | What |
|---|---|---|
| `terraform/bootstrap/` | Zeyad | The only two stacks applied from a laptop: state bucket and GitHub WIF |
| `terraform/modules/foundation/` | Zeyad | APIs, network, service accounts, secrets, Artifact Registry |
| `terraform/modules/data/`, `tasks/`, `monitoring/` | Abdo | Cloud SQL, Redis, R2/CDN, Cloud Tasks, monitoring, budget |
| `terraform/modules/compute/` | Hager | The generic `cloud-run-service` module |
| `terraform/environments/dev/` | Zeyad | Wires the modules together; applied only by GitHub Actions |
| `.github/workflows/` | Zeyad | Terraform PR checks, Terraform apply, service deploys |
| `docs/` | everyone | Decisions (`docs/decisions/`), runbooks (`docs/operations/`) |

Terraform is pinned in [`.terraform-version`](./.terraform-version); every stack declares the same
exact `required_version`, and CI reads the file.

## How changes reach the cloud

1. Open any PR. `terraform-pr` runs fmt, validate, bootstrap tests and linters; the single required
   `terraform-checks` job reports even for docs-only changes. Same-repository PRs also run a
   read-only dev plan using the `DEV_*` variables from
   [`docs/operations/bootstrap.md`](./docs/operations/bootstrap.md); fork plans are skipped.
2. After review and squash merge, `terraform-apply` automatically plans the `main` commit and saves
   the plan in the private state bucket. Review its run summary, then manually dispatch
   `terraform-apply` on `main` with `environment=dev` and `action=apply`; the dev Environment and
   WIF restriction limit apply credentials to `main`. Nobody applies `environments/` from a laptop.
3. Images are built in `backend` and `ai` and deployed by `deploy` with an immutable SHA tag.

Production is not configured in this change. The workflow accepts an environment input for future
extension but currently exposes and validates only `dev`; no prod Terraform root, jobs, or variables
are present.

## Never commit secrets

This repository is public. Commit secret **names** and IAM relationships only. Never commit secret
values, `.tfstate`, `.terraform/`, plan files, or `.tfvars` files with real values. Secret values are
added to Secret Manager out of band; CI credentials live in GitHub repository and Environment
secrets.

## Before the first bootstrap

Run [`scripts/preflight.sh`](./scripts/preflight.sh). It is read-only and changes nothing in GCP.

Part of [Tagwuid](https://github.com/Tagwuid). How we work:
[CONTRIBUTING](https://github.com/Tagwuid/.github/blob/main/CONTRIBUTING.md).
