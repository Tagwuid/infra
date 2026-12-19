# GitHub Workload Identity Federation bootstrap

This is the second and final approved local Terraform apply. It creates only GitHub Actions authentication identities and bindings.

- WIF pool/provider: GitHub OIDC
- Plan identity: `sa-terraform-plan`, read-only plus state-bucket read
- Apply identity: `sa-terraform-apply`, Terraform module roles plus state-bucket write
- Image identity: logical name `sa-ci`; GCP `account_id` is `sa-ci1` because GCP requires at least 6 characters (repository-level writer is added by Z9)

The apply identity is impersonable only when `Tagwuid/infra` runs on `refs/heads/main` in GitHub Environment `dev`. It cannot be obtained from a pull request, fork, or other repository.

Plan credentials are allowlisted for `infra`, `backend`, and `ai`. Live code was confirmed to be in `ai`, so no separate `live` repository is allowlisted.

Do not use JSON keys. Never print plan or state contents. Cloudflare credentials must be supplied through the exact existing GitHub secret `terraform-dev` and the provider environment variable only in jobs that require it.
