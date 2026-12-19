# infra

How our cloud is set up: Google Cloud, Supabase, Cloudflare R2 and DNS, Redis, Cloud Tasks, Modal, uptime checks, and deploys across repos.

One note per service: what was created, where, with which settings, and how to redo it. Terraform modules and environment wiring live in [terraform/](./terraform/).

See the [reserved domain decision](./docs/decisions/domain.md) for the CDN domain, DNS ownership, and future-host proposals.

## Never commit secrets

This repo is public. Write down **where** a secret is stored (Google Secret Manager, Modal, GitHub secrets), never its value.

Part of [Tagwuid](https://github.com/Tagwuid). How we work: [CONTRIBUTING](https://github.com/Tagwuid/.github/blob/main/CONTRIBUTING.md).

## Repository status and next steps

For the complete task inventory, completed work, blockers, manual prerequisites, and end-to-end validation sequence, see [Repository Status, Required Work, and End-to-End Validation](./docs/operations/repository-status.md).
