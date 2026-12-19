# Foundation service accounts

Creates the six plan identities:

- `sa-api`
- `sa-worker`
- `sa-ml` (GCP account ID `sa-ml1` because GCP requires at least six characters)
- `sa-live`
- `sa-task-invoker`
- `sa-ci` (GCP account ID `sa-ci1` because GCP requires at least six characters)

The module grants only:

- `roles/cloudtasks.enqueuer` to `sa-api`
- `roles/iam.serviceAccountUser` on `sa-task-invoker` to `sa-api`

It does not grant `sa-ml` or `sa-live` data, Secret Manager, Redis, R2, or database roles. Invoker bindings for Cloud Run services belong to Hager's `cloud-run-service` module, not this module.

## Inputs

- `project_id`: GCP project in the form `tagwuid-<env>`.

## Outputs

- Individual email outputs for backward compatibility: `api_email`, `worker_email`, `ml_email`, `live_email`, `task_invoker_email`, `ci_email`.
- `service_account_emails`: map containing `api`, `worker`, `ml`, `live`, `task_invoker`, and `ci`.

No service-account keys are created. Application modules consume outputs only.
