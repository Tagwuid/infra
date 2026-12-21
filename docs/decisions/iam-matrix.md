# IAM matrix (dev)

Every grant Terraform makes in Zeyad's stacks, with its scope and reason. No primitive
role (`owner`, `editor`, `viewer`) is granted anywhere, and the tests check this
(`bootstrap/wif`, `service-accounts`). Who may **invoke** each Cloud Run service is set
in `cloud-run-service` (H2) and shown at the end for completeness.

## Runtime identities (Z7 `service-accounts`, Z8 `secrets`, Z9 `artifact-registry`)

| Identity | Role | Scope | Why |
|---|---|---|---|
| `sa-api` | `roles/cloudsql.client` | project | connect to Cloud SQL (private IP, D4) |
| `sa-api` | `roles/cloudtasks.enqueuer` | project, **temporary** | enqueue jobs; moves to the queue once A5 exists (`grant_project_level_enqueuer = false`) |
| `sa-api` | `roles/iam.serviceAccountUser` | on `sa-task-invoker` only | create tasks whose OIDC token is `sa-task-invoker` |
| `sa-api` | `roles/secretmanager.secretAccessor` | per secret (see secret-names.md) | read its secrets |
| `sa-worker` | `roles/cloudsql.client` | project | connect to Cloud SQL |
| `sa-worker` | `roles/secretmanager.secretAccessor` | per secret | read its secrets |
| `sa-ml1` | none | | GPU inference only. No DB, Redis, R2 or secrets (D9) |
| `sa-live` | none | | public by design, no data or secret access (rule 10) |
| `sa-task-invoker` | none at project level | | gets `roles/run.invoker` on `worker` (H2) |
| `sa-ci1` | `roles/artifactregistry.writer` | repo `containers` only | push images from `backend` and `ai` |
| `principalSet .../attribute.repository/Tagwuid/{backend,ai}` | `roles/iam.workloadIdentityUser` | on `sa-ci1` | GitHub Actions in `backend`/`ai` push images without keys |

`cloudsql.client` is project-level because Cloud SQL has no per-instance IAM for it.

## Terraform identities (Z5 `bootstrap/wif`)

Who can impersonate (provider `attribute_condition`): org `Tagwuid` (name **and** ID
`368919551`), repositories `infra`, `backend`, `ai`.

| Identity | Impersonable by | State bucket | Project roles |
|---|---|---|---|
| `sa-terraform-plan` | any workflow in `Tagwuid/infra` | `roles/storage.objectViewer` | `browser`, `serviceusage.serviceUsageViewer`, `compute.networkViewer`, `servicenetworking.viewer`, `iam.serviceAccountViewer`, `iam.securityReviewer`, `secretmanager.viewer`, `artifactregistry.reader`, `cloudsql.viewer`, `redis.viewer`; later (opt-in) `run.viewer`, `cloudtasks.viewer`, `monitoring.viewer` |
| `sa-terraform-apply` | `Tagwuid/infra` **and** `refs/heads/main` **and** Environment `dev` (computed attribute `terraform_apply = allowed`) | `roles/storage.objectAdmin` | `serviceusage.serviceUsageAdmin`, `compute.networkAdmin`, `servicenetworking.networksAdmin`, `iam.serviceAccountAdmin`, `secretmanager.admin`, `artifactregistry.admin`, `cloudsql.admin`, `redis.admin`; later (opt-in) `run.admin`, `iam.serviceAccountUser`, `cloudtasks.admin`, `monitoring.editor`; `resourcemanager.projectIamAdmin` **with an IAM condition**: it may only grant or revoke `cloudtasks.enqueuer` and `cloudsql.client` |

### Review: plan identity

- Has no write role. A validation rejects any role matching admin, editor, writer, owner,
  accessor, `secretVersion` or `user`.
- Reads secret **metadata** only (`secretmanager.viewer`), never payloads.
- `iam.securityReviewer` is needed to read IAM policies during refresh (`getIamPolicy` on the
  project, service accounts, secrets and the registry). It grants list/get of policies only.
- Cannot take the state lock (`objectViewer`), so plans run with `-lock=false`.
- **Known gap (finding F-A3-1):** refreshing Abdo's Redis instance calls `getAuthString`
  (`roles/redis.admin` only), and refreshing its secret version calls `:access`. Once Redis
  exists, a refreshing plan fails with this identity. A team decision is needed (see final-audit.md).

### Review: apply identity

- Every role maps to a resource type in the configuration. `serviceUsageAdmin` covers
  project-services; `networkAdmin` and `networksAdmin` cover network and peering;
  `serviceAccountAdmin` covers accounts and their IAM; `secretmanager.admin` covers secrets
  and their IAM; `artifactregistry.admin` covers the registry and its IAM; `cloudsql.admin` and
  `redis.admin` cover A2 and A3; the opt-in roles cover H2, A5 and A6.
- The admin roles are the narrowest predefined roles that include the needed `setIamPolicy`
  (secrets, accounts, registry). A custom role would be narrower; possible later.
- `projectIamAdmin` is limited by `modifiedGrantsByRole`, so the identity cannot grant
  itself or anyone else any other project role.
- `storage.objectAdmin` is on the state bucket only, not project-wide.
- **Not covered:** A7 budget (billing account permissions are outside the project), Cloudflare
  (separate API token).

## Invokers (H2, for completeness)

| Service | Invoker |
|---|---|
| `api`, `live` | `allUsers` (public on purpose, rule 10) |
| `worker` | `sa-task-invoker` |
| `ml` | `sa-worker` |
