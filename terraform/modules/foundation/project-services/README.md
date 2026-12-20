# project-services (Z1)

Enables the Google APIs the Tagwuid modules need. Owner: Zeyad.

It does **not** create the project or touch billing: `tagwuid-dev` and its billing link are created by
hand (decision D2), and `google_project` is never managed by Terraform.

## One-time manual step

Terraform enables APIs through the Service Usage API, so these two must be enabled by hand once, by
someone with `roles/serviceusage.serviceUsageAdmin` on the project:

```sh
gcloud services enable serviceusage.googleapis.com cloudresourcemanager.googleapis.com --project=tagwuid-dev
```

The bootstrap stacks (state bucket, WIF) run before this module, so `storage`, `iam`,
`iamcredentials` and `sts` must also be enabled by hand once (see `docs/operations/bootstrap.md`).
Listing them here too is safe: enabling an enabled API is a no-op.

New APIs can take a few minutes to propagate. If the first apply fails with `SERVICE_DISABLED` or
`has not been used in project ... before or it is disabled`, re-run the apply after 2-5 minutes.

## Inputs

| Name | Type | Default | Description |
|---|---|---|---|
| `project_id` | `string` | - | `tagwuid-dev` / `tagwuid-prod`, optional `-suffix` (D2) |
| `enabled_services` | `set(string)` | the list below | APIs to enable |

## Outputs

| Name | Description |
|---|---|
| `enabled_services` | Sorted API names, read from the resources (use it, or `depends_on = [module.project_services]`, to order other modules after API enablement) |

## APIs

| API | Used by |
|---|---|
| serviceusage, cloudresourcemanager | Terraform itself (manual first enable) |
| iam, iamcredentials, sts | service accounts, Workload Identity Federation |
| compute, servicenetworking | VPC, subnet, private service access |
| run | Cloud Run services (H2-H6) |
| artifactregistry | container images (Z9) |
| secretmanager | secrets (Z8) |
| sqladmin | Cloud SQL (A2) |
| redis | Memorystore (A3) |
| cloudtasks | analysis queue (A5) |
| monitoring, logging | dashboards and alerts (A6) |
| storage | Terraform state bucket |
| cloudbilling, billingbudgets | budget alert (A7) |

APIs use `disable_on_destroy = false`, so removing this module never disables an API that something
else still uses.
