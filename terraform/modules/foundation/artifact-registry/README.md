# Artifact Registry

Creates the `containers` Docker repository in `europe-west1` for `backend`, `ai`, and `live` images.

- Tags are expected to be short commit SHAs; `latest` is not deployed.
- The repository writer role is bound only to `sa-ci` (`sa-ci1` GCP account ID).
- Untagged images older than 7 days are deleted.
- The last 30 tagged versions are retained by default.

Full image path format:

```text
europe-west1-docker.pkg.dev/tagwuid-dev/containers/<backend|ai|live>:<short-sha>
```
