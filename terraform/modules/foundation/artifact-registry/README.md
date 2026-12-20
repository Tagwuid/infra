# artifact-registry (Z9)

One Docker repository for every Tagwuid image (rule 6.2). Owner: Zeyad.

| Setting | Value |
|---|---|
| Repository | `containers` in `europe-west1` |
| Images | `backend` (api + worker), `ai` (ml), `live` |
| Tags | short commit SHA, **immutable** (`docker_config.immutable_tags`); never `latest` |
| Cleanup | untagged versions deleted after 7 days; the newest 30 tagged versions per image are always kept |
| Write access | `roles/artifactregistry.writer` for the CI account (`sa-ci1`) on this repository only |

Cloud Run pulls with its own service agent in the same project, so runtime accounts need no
registry role. Image path: `europe-west1-docker.pkg.dev/<project>/containers/<image>:<sha>`.

## Inputs

| Name | Type | Default | Description |
|---|---|---|---|
| `project_id` | `string` | - | `tagwuid-<env>` |
| `env` | `string` | `dev` | label |
| `region` | `string` | `europe-west1` | or fallback `europe-west4`; same region as Cloud Run |
| `ci_service_account_email` | `string` | - | service-accounts output `ci_email` |
| `keep_tagged_versions` | `number` | `30` | rollback window (min 5) |

## Outputs

`registry_id`, `registry_path`, `image_repositories` (`backend`/`ai`/`live` => path without tag).
