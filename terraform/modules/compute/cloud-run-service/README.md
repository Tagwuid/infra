# Module: cloud-run-service

Reusable wrapper around `google_cloud_run_v2_service` (+ additive invoker IAM). Used for all four Tagwuid services (`api`, `worker`, `ml`, `live`); service-specific values live in `environments/<env>`, never here.

Owner: Hager (`compute`).

## What it creates

- 1 Cloud Run v2 service (optional GPU, Direct VPC egress, Cloud SQL mount, Secret Manager env vars, startup probe)
- `roles/run.invoker` for `allUsers` only if `allow_unauthenticated = true`
- `roles/run.invoker` for each entry in `invoker_members` (additive)

## What it does NOT create (owned elsewhere)

Service accounts and their roles, Secret Manager secrets and accessor grants, VPC/subnet, Cloud SQL, Memorystore, Cloud Tasks queue, Artifact Registry, R2, monitoring/alerts, project API enablement.

## Inputs

**Required (no default, by design):** `project_id`, `name`, `location`, `labels`, `image`, `container_port`, `cpu`, `memory`, `min_instances`, `max_instances`, `concurrency`, `timeout_seconds`, `ingress`, `service_account_email`.

**Optional:** `description`, `deletion_protection` (true), `command`/`args` (image defaults), `env_vars` ({}), `secret_env_vars` ({}), `cpu_idle` (true), `startup_cpu_boost` (false), `gpu` (null), `execution_environment` (null), `startup_probe` (null; mandatory with `gpu`), `vpc_access` (null), `cloud_sql_instances` ([]), `allow_unauthenticated` (false), `invoker_members` ({}).

Validations and preconditions:
- `labels` must contain `app`, `env` and `component` (naming rules, section 6.2). `managed_by = "terraform"` is added by the module.
- GPU needs `cpu_idle = false` and a `startup_probe`.
- `startup_probe.port` is required when `type = "tcp"`.
- `min_instances <= max_instances`.

## Outputs

`id`, `name`, `location`, `uri`, `latest_ready_revision`, `service_account_email`.

## Example

Example call from an environment:

```hcl
module "ml" {
  source = "../../modules/compute/cloud-run-service"

  project_id            = var.project_id
  location              = var.region
  name                  = "ml"
  labels                = { app = "tagwuid", env = "dev", component = "ml" }
  image                 = var.ml_image
  container_port        = var.ml_port
  cpu                   = "4"
  memory                = "16Gi"
  gpu                   = { type = "nvidia-l4", count = 1, zonal_redundancy_disabled = true }
  cpu_idle              = false
  min_instances         = 0
  max_instances         = 1
  concurrency           = 1
  timeout_seconds       = 480
  ingress               = "INGRESS_TRAFFIC_ALL"
  service_account_email = module.service_accounts.ml_email
  invoker_members       = { worker = "serviceAccount:${module.service_accounts.worker_email}" }
  startup_probe         = { type = "http", path = var.ml_health_path }
}
```

`invoker_members` is a map with **static keys** (`worker` above). Values may come from other modules created in the same apply; a list of members would fail at plan time in that case.

## Image handling (rule 7)

Terraform owns the service settings, the deploy workflow owns the image. `image` is in `ignore_changes`, so the first apply uses the placeholder image passed in `image` and later image changes made by the deploy workflow are never reverted.

## Limitations

- Provider constraint is `>= 6.30.0, < 9.0.0`. GPU arguments were written against the 6.x/7.x docs; confirm with `terraform init && terraform validate` against the version locked by the environment.
- One container per service; no sidecars, liveness probe, custom domains, or traffic splitting.
- `allUsers` invoker may be blocked by an org policy (domain restricted sharing).
