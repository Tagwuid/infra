# infra

Terraform and deployment automation for Tagwuid infrastructure.

- GCP is the compute and data platform in `tagwuid-dev` and future `tagwuid-prod`.
- Cloudflare R2 provides object storage and CDN delivery.
- Cloud SQL is the application database; Supabase remains an authentication provider for the MVP.
- `live` code lives in the `ai` repository and is deployed centrally from this repository.

The proposed repository layout, ownership boundaries, decisions, and dependency order are documented in the team plan. Terraform modules and environment wiring live in [`terraform/`](./terraform/).

See the [reserved domain decision](./docs/decisions/domain.md) for the CDN domain and DNS ownership.

## Never commit secrets

This repository is public. Store secret values only in Google Secret Manager or GitHub Actions secrets. Commit secret names and IAM relationships, never values, `.tfstate`, `.terraform/`, or secret `.tfvars` files.

## Manual preflight

Run [`scripts/preflight.sh`](./scripts/preflight.sh) locally before the first infrastructure bootstrap. It performs only read-only checks and does not change GCP resources.

Part of [Tagwuid](https://github.com/Tagwuid). How we work: [CONTRIBUTING](https://github.com/Tagwuid/.github/blob/main/CONTRIBUTING.md).
