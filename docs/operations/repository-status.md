# Repository Status, Required Work, and End-to-End Validation

This document describes the current state of `Tagwuid/infra` and the exact next steps needed to make the infrastructure work together safely. It is based on the team plan, the repository state at `main`, and the task branches prepared for review.

## 1. Current repository state

`main` contains PRs #51–#58:

| Work | Commit | Result |
|---|---|---|
| Z6 network | `c8fb029` | Merged |
| Z7 service accounts | `3d7afe7` | Merged |
| Z8 secrets | `0063e23` | Merged |
| A2 Cloud SQL | `5d239be` | Merged |
| A3 Redis | `a54dfb7` | Merged |
| A4 R2/CDN | `55ca684` | Merged |
| A1 Cloud SQL settings | `a0d64b7` | Merged |
| Z11 dev wiring | `c3c522a` | Merged |

No task branch is merged unless a pull request explicitly says so. The repository currently has separate draft/implementation branches for Zeyad's work and one exact-version pinning branch.

No real GCP infrastructure has been created or changed by this documentation or implementation work. No Terraform apply or real plan was run.

## 2. Repository layout

```text
infra/
├── .github/
│   ├── CODEOWNERS
│   └── workflows/
│       ├── terraform-pr.yml
│       ├── reusable-terraform.yml
│       ├── terraform-apply.yml
│       └── deploy.yml
├── terraform/
│   ├── bootstrap/
│   │   ├── state-bucket/
│   │   └── wif/
│   ├── environments/
│   │   └── dev/
│   └── modules/
│       ├── foundation/
│       │   ├── network/
│       │   ├── service-accounts/
│       │   ├── secrets/
│       │   ├── project-services/
│       │   └── artifact-registry/
│       └── data/
│           ├── cloud-sql/
│           ├── redis/
│           ├── r2/
│           └── cdn/
├── docs/
│   ├── decisions/
│   ├── operations/
│   └── architecture/
├── scripts/
└── README.md
```

## 3. What is already implemented in `main`

### Z6: network

The dev environment has a custom VPC, regional subnet, Private Google Access, reserved private-service range, and service networking connection. Cloud SQL and Redis consume the network through module outputs.

Files of interest:

- `terraform/modules/foundation/network/main.tf`
- `terraform/modules/foundation/network/variables.tf`
- `terraform/modules/foundation/network/outputs.tf`
- `terraform/modules/foundation/network/README.md`

### Z7: service accounts

API and Worker service accounts currently exist on `main`.

### Z8: Secret Manager

DB username/password, Redis AUTH, and R2 key secret containers exist with API/Worker secret access.

### Z11: dev environment wiring

The dev module wires network, service accounts, secrets, Cloud SQL, Redis, R2, and CDN together using Terraform variables and outputs.

### Abdo: data modules

The data modules provide Cloud SQL, Redis, R2/CDN, and supporting decisions. These resources must not be redesigned or renamed inside Zeyad-owned tasks.

## 4. Complete task status

| Task | Status | Definition of done | Current result |
|---|---|---|---|
| Z1 project-services | Implemented on branch, not merged | Module exists, exact pins, README, example, mock test | Static validation passed: mock test 1/1 |
| Z2 state bucket | Implemented on branch, not merged | Module exists, security settings, runbook, test | Static validation passed: 1/1 |
| Z3 repo foundation | Implemented on branch, not merged | CODEOWNERS, README, branch script, preflight, naming audit | No GitHub authentication/branch protection execution |
| Z4 Terraform PR workflow | Implemented on branch, not merged | PR static checks, plan, fork protections, summary | YAML drafted; actionlint/tflint not fully run locally |
| Z5 WIF bootstrap | Implemented on branch, not merged | WIF pool/provider, two Terraform identities, restricted apply binding | Static validation passed: 1/1 |
| Z6 network | Present on main | Custom VPC, subnet, private access | Needs naming review but functional intent is present |
| Z7 service accounts | Present on main | Exact six identities, least privilege | Blocking: only API/Worker identities exist |
| Z8 secrets | Present on main | Exact names and per-secret IAM | Blocking: incomplete secret set and access model |
| Z9 Artifact Registry | Implemented on branch, not merged | `containers` repo, cleanup, immutable design, sa-ci writer | Static validation passed: 1/1 |
| Z10 Terraform apply | Implemented on branch, not merged | Protected Environment, plan/apply, no PR apply | YAML drafted; WIF variables absent |
| Z11 dev wiring | Present on main | Correct module wiring and backend | Needs backend and interface fixes |
| Z12 deploy workflow | UNTESTED draft, not merged | Rollout, health, rollback | Hager H2/H8 and health paths are missing |
| Z13 prod environment | Not started | Prod module and recovery docs | Out of scope for this phase |
| Z14 end-to-end test | Not started | Async/live/fallback test | Blocked by Hager/Abdo implementation |
| Z15 pre-prod review | Not started | Security/cost/load validation | Blocked by Z14 |
| A5 Cloud Tasks | Not present | Queue and SA API enqueue permissions | External teammate work |
| H2/H3/H4/H5/H6/H7/H8 | Not present | Cloud Run modules and image workflows | External teammate work |

## 5. Blocking defects in merged work

### Z7: blocking

`terraform/modules/foundation/service-accounts/main.tf` creates only:

- `tajweed-api`
- `tajweed-worker`

It does not create:

- `sa-api`
- `sa-worker`
- `sa-ml`
- `sa-live`
- `sa-task-invoker`
- `sa-ci`

The plan requires least-privilege identities. `sa-live` and `sa-ml` must receive no data or secret roles.

### Z8: blocking

The current module creates and grants access to:

- Cloud SQL username
- Cloud SQL password
- Redis AUTH
- R2 access key ID
- R2 secret access key

Missing agreed names/include:

- `DATABASE_URL`
- `TICKET_SIGNING_KEY` private key
- `TICKET_PUBLIC_KEY` as a non-secret environment variable
- Redis CA
- Supabase URL/key names
- Push notification token
- R2 exact secret names

Only `sa-api` should read the ticket private key. `sa-live` and `sa-ml` must not receive secret/data access.

### Z11: blocking

The environment needs:

- A GCS backend with prefix `dev`
- Exact Terraform/provider version pins
- Complete module interfaces
- A follow-up for secrets and service-account outputs
- No duplicate resource ownership

The existing dev module does not deploy Hager's four Cloud Run services because those modules do not yet exist.

## 6. Naming decisions and stateful risks

The detailed audit is in `docs/decisions/naming-audit.md`.

### Findings

- Service accounts use `tajweed-api` and `tajweed-worker` instead of the plan names.
- Cloud SQL uses a Tajweed-style instance/database name instead of `db` and `tagwuid`.
- Redis uses `tajweed-dev-redis` instead of `cache`.
- R2 uses `tagwuid-dev-private-audio` and `tagwuid-dev-public-assets` instead of the examples `tagwuid-dev-recordings` and `tagwuid-dev-public`.
- Several resources include environment text inside GCP project resource names.
- Required labels are incomplete in some teammate modules.
- Secret IDs use mixed Tajweed-style names instead of agreed UPPER_SNAKE_CASE names.

### HIGH-risk stateful resources

Do not rename or replace these resources blindly:

- Cloud SQL instance and database
- Redis instance
- R2 buckets

Renaming stateful resources can destroy or replace data. Keep Abdo's existing R2 names unless the team formally updates the plan. Cloud SQL and Redis renaming should wait for a migration/replacement decision.

## 7. Security model

### State and plan safety

- `.tfstate`, `.terraform/`, `*.tfvars`, and plan artifacts are excluded from Git.
- Plans may contain secret values and must not be printed into public PR comments.
- A plan comment must show only categories and summaries, never plan file contents.
- PR forks must not receive Cloudflare secrets or WIF plan credentials.
- State bucket object access is split between plan and apply identities.

### Identity model

- `sa-terraform-plan`: read-only, state read, PR workflows only.
- `sa-terraform-apply`: Terraform-required roles, state write, protected `dev/main` only.
- `sa-ci`: Artifact Registry writer only. GCP account ID is `sa-ci1` because GCP requires six characters; its display name can remain `sa-ci`.
- `sa-live`: no data or secret roles.
- `sa-ml`: no database, Redis, R2, or secret roles.

### WIF restrictions

The apply identity must be impossible to obtain from:

- pull requests
- fork workflows
- repositories other than `Tagwuid/infra`
- branches other than `main`
- environments other than `dev`

The plan identity allowlist is:

- `Tagwuid/infra`
- `Tagwuid/backend`
- `Tagwuid/ai`

A separate `Tagwuid/live` repository is not included.

## 8. What must be done manually

### A. GitHub setup

1. Authenticate GitHub CLI with an authorized maintainer:

```powershell
gh auth login
```

2. Confirm real GitHub handles for Zeyad, Hager, and Abdo.
3. Replace `@TODO-zeyad`, `@TODO-hager`, and `@TODO-abdo` in CODEOWNERS.
4. Create the `dev` GitHub Environment.
5. Add required reviewers.
6. Configure repository or Environment variables:

- `WIF_PROVIDER_NAME`
- `TERRAFORM_PLAN_SERVICE_ACCOUNT`
- `TERRAFORM_APPLY_SERVICE_ACCOUNT`
- `DEPLOY_SERVICE_ACCOUNT` after Z12 is ready

7. Confirm the existing Cloudflare secret name is `terraform-dev`.
8. Apply branch protection using `scripts/configure-branch-protection.sh` only after review.

### B. GCP setup

Only a person with explicit authorization may perform these actions.

1. Confirm or create `tagwuid-dev`.
2. Confirm billing is linked.
3. Run `scripts/preflight.sh` locally.
4. Fix every FAIL from the preflight script.
5. Apply Z1 project-services locally only if the APIs are not already enabled.
6. Apply Z2 state-bucket locally and no later than once.
7. Migrate state-bucket state using prefix `bootstrap/state-bucket`.
8. Apply Z5 WIF locally and no later than once.
9. Migrate WIF state using prefix `bootstrap/wif`.
10. Stop: do not run any additional local Terraform apply.

## 9. Preflight script

`scripts/preflight.sh` performs read-only checks for:

- gcloud authentication
- gcloud installation
- project existence
- billing linkage
- selected IAM permissions
- required APIs
- state bucket existence

It must PASS all checks before Z2 or Z5 is applied.

## 10. Static validation sequence

Run this sequence locally or in CI:

```powershell
terraform fmt -check -recursive
terraform init -backend=false -input=false
terraform validate
terraform test
bash scripts/check-naming.sh
```

The naming script runs in warning mode by default so it does not block existing teammate violations immediately.

Enable blocking mode after the team resolves the naming audit:

```powershell
$env:NAMING_AUDIT_STRICT="true"
bash scripts/check-naming.sh
```

## 11. Next step: first safe integration test

Do not deploy application services first. Validate infrastructure in this order.

### Phase 1: repository merge gates

1. Merge Z1, Z2, Z3, Z5, Z9, Z4, Z10, and the pinning follow-up in dependency order.
2. Merge only after one approval and after the static suite is green.
3. Review each PR for delete/replace, IAM changes, public access, and cost increases.
4. Confirm no `.tfstate`, `.tfvars`, secret values, plan artifacts, or `.terraform/` files are tracked.

### Phase 2: bootstrap

1. Run and pass `scripts/preflight.sh`.
2. Apply Z1 project services locally if needed.
3. Apply Z2 state bucket locally and migrate state.
4. Apply Z5 WIF locally and migrate state.
5. Configure GitHub WIF variables and the `dev` Environment.
6. Re-run Terraform static checks through Z4 PR workflow.

### Phase 3: review and repair merged modules

1. Create a small Z7 follow-up PR for exact SA names and missing identities.
2. Create a small Z8 follow-up PR for complete secret names and per-secret IAM.
3. Create a Z11 follow-up PR for backend and module interface corrections.
4. Do not rename stateful Cloud SQL, Redis, or R2 resources without a migration plan.

### Phase 4: teammate dependencies

1. Hager completes H2 generic Cloud Run module.
2. Hager completes H7/H8 image build/push workflows.
3. Abdo completes A5 Cloud Tasks and A8 migration workflow.
4. Hager/Abdo add the missing service interfaces.
5. Zeyad wires H3/H4/H5/H6 into Z11 only after interfaces are announced.

### Phase 5: network and data smoke tests

After a real approved apply:

1. Confirm VPC and subnet exist in `europe-west1`.
2. Confirm Private Google Access is enabled.
3. Confirm private-service connection is active.
4. Confirm Cloud SQL has private IP only and no public IP.
5. Confirm Redis private connectivity and AUTH secret write.
6. Confirm R2 and CDN objects are accessible over the configured CDN domain.
7. Confirm no service account has primitive owner/editor/viewer roles except documented plan/apply needs.

### Phase 6: application integration

Test in this order:

1. Deploy API with a known image SHA.
2. Deploy Worker with the same backend image SHA.
3. Deploy ML with a known AI image SHA.
4. Deploy Live with the live image SHA from the AI repository.
5. Create a test task in the API.
6. Confirm Cloud Tasks dispatches to Worker.
7. Confirm Worker invokes ML.
8. Confirm Worker/ML result status transitions.
9. Confirm API receives or publishes the async result through Redis WebSocket/fallback notification.
10. Confirm Live ticket public-key verification and WebSocket reconnect behavior.
11. Confirm Live fallback to the async path.

### Phase 7: deployment rollback

1. Deploy a first revision and health-check it with no traffic.
2. Record the previous revision name.
3. Shift traffic only after the health check passes.
4. Deploy a second revision.
5. Repeat health check and traffic shift.
6. Invoke the Z12 rollback input with the known previous revision.
7. Confirm traffic returns to the previous revision and the Live session behavior remains acceptable.

## 12. Acceptance criteria for the whole system

The system is ready for integrated testing when:

- `main` has exact Terraform/provider pins.
- Z1–Z12 design PRs are reviewed or merged.
- Z7, Z8, and Z11 follow-up defects are closed.
- Preflight is fully green.
- Z2 and Z5 bootstrap applications are complete and documented.
- GitHub branch protection and required reviewers are active.
- WIF plan and apply credentials work only under the required conditions.
- Cloud SQL, Redis, R2/CDN, and private networking are healthy.
- API, Worker, ML, and Live deployment modules exist and can be addressed as `api`, `worker`, `ml`, and `live`.
- Health paths are confirmed and replace `TODO-CONFIRM`.
- Secrets exist as names only and values were added out of band.
- One end-to-end async test and one Live/fallback test pass.

## 13. Known TODO-CONFIRM items

- Real GitHub handles for Zeyad, Hager, and Abdo.
- Health endpoint paths for API, Worker, ML, and Live.
- Exact health timeout/session timeout values.
- Live concurrency, max instances, and CPU/GPU decision.
- WIF provider/resource variable values after bootstrap.
- Whether R2 names remain existing Abdo names or the plan is formally changed.
- Secret values are intentionally unknown and must never be placed in this repository.

## 14. Pull request and branch checklist

Before merging each task:

- PR title follows `Z<number>: short title`.
- Branch follows `feat/<issue>-<slug>`.
- Commit follows Conventional Commits.
- PR body contains `Closes #<issue>`.
- One approval is required.
- Plan summary flags delete/replace, IAM, public access, and cost.
- No secret values or state/plan files are visible.

## Follow-up run results

| Task | Branch | Status | Static result |
|---|---|---|---|
| Z6 | `feat/z6-complete-network` | Pushed follow-up | fmt/validate/test: 1 passed |
| Z7 | `feat/z7-complete-service-accounts` | Pushed follow-up | fmt/validate/test: 1 passed |
| Z8 | `feat/z8-complete-secrets` | Pushed follow-up | fmt/validate/test: 1 passed |
| Z11 | `feat/z11-complete-dev` | Pushed follow-up | validate/test: 1 passed |
| Z1 | `feat/z1-project-services` | Existing draft improved/pushed | Mock test passed earlier |
| Z2 | `feat/z2-state-bucket` | Existing draft/pushed | Mock test passed earlier |
| Z3 | `feat/z3-repository-foundation` | Existing draft/pushed; naming audit improved | Static scripts not yet executed in CI |
| Z4 | `feat/z4-terraform-pr` | Existing draft/pushed; TFLint pinned | Workflow static validation pending GitHub auth |
| Z5 | `feat/z5-workload-identity` | Existing draft/pushed; apply role set improved | fmt/validate/test: 1 passed |
| Z9 | `feat/z9-artifact-registry` | Existing draft/pushed; immutable tags added | fmt/validate/test: 1 passed |
| Z10 | `feat/z10-terraform-apply` | Existing draft/pushed | Workflow static validation pending |
| Z12 | `feat/z12-deploy-workflow` | UNTESTED draft/pushed | Blocked by Hager H2/H8 and health paths |

PR creation was not attempted because GitHub CLI is not authenticated. Branch names and PR URLs are available locally for manual creation.
