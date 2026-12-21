# ADR: GitHub Workload Identity Federation and Terraform identities (Z5)

Status: proposed in the Z2+Z5 PR. Date: 2026-12-20.

## Decision

- GitHub OIDC through one pool (`tagwuid-github`) and provider (`github`); no JSON keys.
- The provider accepts only tokens from organization `Tagwuid` (name **and** immutable ID
  `368919551`) and repositories `infra`, `backend`, `ai`. `live` code is in `ai` (D6), so no
  separate repository is allowed.
- `sa-terraform-plan`: read-only roles, impersonable by any `Tagwuid/infra` workflow.
- `sa-terraform-apply`: impersonable only when repository = `Tagwuid/infra`, ref =
  `refs/heads/main` and the job runs in GitHub Environment `dev` (which has required reviewers and
  a main-only deployment policy).
- `sa-ci` (image push for `backend`/`ai`) belongs to the service-accounts module (Z7), so each
  service account has one owner; it is bound to the pool from there.

## Why this shape

- IAM Conditions cannot read workload-identity attributes, so restrictions are enforced by the
  provider (`attribute_condition`) and by a computed attribute (`attribute.terraform_apply`) that
  the apply binding matches. The first draft put `attribute.*` inside IAM Conditions, which the API
  rejects.
- The computed attribute reads only `sub`, `ref` and `repository`, which GitHub sends in every
  token. The environment is taken from the `sub` suffix, so a token without an environment maps
  cleanly to `denied` instead of failing the exchange.
- Plan credentials are not given to `backend`/`ai`: Terraform state contains secret values (for
  example the Redis AUTH string), and the plan identity reads state.
- The plan identity cannot write the state lock, so plans use `-lock=false`; applies lock normally.

## Consequences

- The apply identity holds `roles/resourcemanager.projectIamAdmin`, limited by a
  `modifiedGrantsByRole` condition to the two roles the service-accounts module grants.
- Roles for modules that are not merged yet (Cloud Run, Cloud Tasks, monitoring) are opt-in via
  `enable_pending_module_roles`; enabling them means re-applying this stack from a laptop.
- `google.subject` is limited to 127 characters; very long branch names in `backend`/`ai` would
  fail to authenticate.
