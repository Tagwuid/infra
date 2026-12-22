# bootstrap/state-bucket (Z2)

Creates the GCS bucket that holds every Terraform state of the project. Owner: Zeyad.

This is the first of the **only two stacks applied from a laptop** (the second is
`bootstrap/wif`). Everything else is applied by GitHub Actions. Exact commands, prerequisites and
recovery steps: [`docs/operations/bootstrap.md`](../../../docs/operations/bootstrap.md).

| Setting | Value |
|---|---|
| Name | `<project-id>-tfstate`, e.g. `tagwuid-dev-tfstate` (rule 6.2) |
| Location | `europe-west1` (D1) |
| Access | uniform bucket-level access, public access prevention **enforced** |
| Versioning | on; live saved plans expire after 7 days, their noncurrent versions after 1 day; old state versions deleted after 30 days, at most 50 kept per object |
| Destroy | `prevent_destroy = true`, `force_destroy = false` |

The bucket stores its own state under the prefix `bootstrap/state-bucket` (see `backend.tf`); the
first apply uses a temporary local backend and is then migrated into the bucket.

IAM on the bucket is **not** set here: `bootstrap/wif` grants the plan identity read access and the
apply identity write access, so this stack has no dependency on the identities.

The saved-plan lifecycle rules match only the `tfplans/` prefix. Terraform state objects are not
subject to those 7-day/1-day rules.

## Inputs

| Name | Type | Default | Description |
|---|---|---|---|
| `project_id` | `string` | - | `tagwuid-<env>` (optional D2 suffix) |
| `env` | `string` | `dev` | label value |
| `region` | `string` | `europe-west1` | `europe-west1` or fallback `europe-west4` |
| `bucket_name` | `string` | `null` | override; null = `<project_id>-tfstate` |
| `noncurrent_version_days` | `number` | `30` | days an old state version is kept |
| `max_noncurrent_versions` | `number` | `50` | max old versions per state object |

## Outputs

`bucket_name`, `bucket_url`.

State files can contain secret values (for example the Redis AUTH string written by the `redis`
module). Never download, print or commit them.
