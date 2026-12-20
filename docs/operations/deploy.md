# Deploying a service to dev (Z12, draft)

> **Status: draft, never run against real services.** It needs the Cloud Run
> services from H2–H6 to be applied by Terraform and the images from H8.

Workflow: `.github/workflows/deploy.yml` (Actions → **deploy** → *Run workflow*, branch `main`).

| Input | Meaning |
|---|---|
| `service` | `api`, `worker`, `ml` or `live` (Cloud Run service names, plan 6.2) |
| `image_sha` | the commit SHA tag pushed by the app repo (7–40 hex). `latest` is refused |

Image per service (plan 6.2): `api` and `worker` → `backend`, `ml` → `ai`, `live` → `live`.
The full image is `europe-west1-docker.pkg.dev/<project>/containers/<image>:<sha>`.

## What the workflow does

1. Waits for a required reviewer (environment `dev`; deploys run from `main` only).
2. Checks the image exists in Artifact Registry and records the image now serving.
3. `gcloud run deploy --no-traffic --tag sha-<sha7>`: gcloud waits until the new
   revision is Ready, so the startup probe (H2) has passed.
4. `api` and `live` only: HTTP health check on the tag URL, using
   `HEALTH_PATH_API` / `HEALTH_PATH_LIVE` (GitHub variables, **TODO-CONFIRM** with H8/H11).
   `worker` (internal ingress) and `ml` (needs an identity token) rely on the startup probe.
5. Sends 100% of traffic to the latest revision and removes the tag.
6. Checks health again. If any step fails, it deploys the previous image again
   and sends 100% to latest.

## Rollback

Run the workflow again with the previous good SHA. Rolling back by redeploying an
image (instead of pinning traffic to an old revision) keeps the service at
"100% to latest", which is what Terraform declares in H2. A revision pin would be
undone by the next `terraform apply`, and the traffic would go back to the bad revision.

## `live` sessions

Moving traffic does not move open WebSocket sessions. Clients of the old revision
are disconnected when its instances stop. The app reconnects and resumes from the
last confirmed word (D9). Deploy `live` when few sessions are open.

## Identity

The job authenticates through WIF as `DEPLOY_SA`, or as `TF_APPLY_SA` when
`DEPLOY_SA` is not set (**TODO-CONFIRM**: whether a separate deploy identity is wanted).
The apply SA can do this only after the pending roles `roles/run.admin` and
`roles/iam.serviceAccountUser` are enabled in `terraform/bootstrap/wif`
(`enable_pending_module_roles = true`). The WIF binding already limits it to
repo `infra`, ref `main` and environment `dev`.

## Before the first run

- [ ] H2–H6 merged and applied (services exist, Terraform ignores the image)
- [ ] H8 pushes `backend`, `ai`, `live` images tagged with the commit SHA
- [ ] `HEALTH_PATH_API` and `HEALTH_PATH_LIVE` set (TODO-CONFIRM)
- [ ] Pending roles enabled on the apply SA (bootstrap/wif, local apply)
- [ ] Test a rollback once: deploy a SHA, then the previous SHA

## Known interaction to fix in H2 (Hager)

`terraform/modules/compute/cloud-run-service` ignores only the image. Do not change
traffic with gcloud by hand. The next apply resets it to 100% latest.
