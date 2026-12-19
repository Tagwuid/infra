# ADR: Workload Identity Federation and Terraform identities

## Decision

Use GitHub OIDC Workload Identity Federation with no JSON keys.

There are two Terraform identities:

- `sa-terraform-plan`: read-only project viewer plus state-bucket object read. It can be impersonated only from allowlisted Tagwuid repositories for PR or main plan workflows.
- `sa-terraform-apply`: module-required roles plus state-bucket object write. It can be impersonated only from `Tagwuid/infra` on `refs/heads/main` in the protected GitHub Environment `dev`.

A separate `sa-ci` identity exists for image publication. It is logical plan name `sa-ci`; GCP account ID is `sa-ci1` because GCP requires at least 6 characters. It is usable only from `Tagwuid/backend` and `Tagwuid/ai` and has repository-level Artifact Registry writer access once Z9 is wired.

## Conditions

The WIF provider requires `assertion.repository_owner == 'Tagwuid'`. Apply impersonation additionally requires repository `Tagwuid/infra`, ref `refs/heads/main`, and environment `dev`. Plan impersonation requires an allowlisted repository and is limited to PR refs or main plan workflows.

Live code is in `Tagwuid/ai`; no separate `live` repository is allowlisted.

## Why a second bootstrap

Normal Terraform state is remote in GCS, but WIF and the identities needed for GitHub to authenticate do not exist until one bootstrap apply creates them. Z5 is therefore the second and final approved local apply after Z2 creates the state bucket. No other local applies are permitted.

## Risks

Terraform state and plan artifacts can contain sensitive values and must never be printed or committed. Plan artifacts have short retention and must not come from fork PRs. State bucket access is split: plan read-only and apply write. The Cloudflare API token is referenced only as the existing GitHub secret `terraform-dev` and exposed only to provider jobs that need it.
