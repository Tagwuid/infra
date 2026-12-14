# infra

How our cloud is set up: Google Cloud, Supabase, Cloudflare R2 and DNS, Redis, Cloud Tasks, Modal, uptime checks, and deploys across repos.

One note per service: what was created, where, with which settings, and how to redo it. Infrastructure as code (Terraform) may come later.

## Never commit secrets

This repo is public. Write down **where** a secret is stored (Google Secret Manager, Modal, GitHub secrets), never its value.

Part of [Tagwuid](https://github.com/Tagwuid). How we work: [CONTRIBUTING](https://github.com/Tagwuid/.github/blob/main/CONTRIBUTING.md).
