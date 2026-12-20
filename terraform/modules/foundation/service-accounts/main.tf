# Runtime and CI service accounts with least-privilege IAM (Z7).
#
# Who may INVOKE each Cloud Run service is set by cloud-run-service (H2):
#   sa-task-invoker -> worker, sa-worker -> ml, allUsers -> api and live.
# Secret access is set per secret by the secrets module (Z8).
# Artifact Registry write for sa-ci is set on the repository by Z9.
# Everything left is granted here.

locals {
  # Logical name => GCP account ID. IDs must be 6-30 characters, so the plan's
  # sa-ml and sa-ci (5 characters) are created as sa-ml1 and sa-ci1
  # (docs/decisions/service-account-ids.md). Always consume the email outputs.
  accounts = {
    api          = { account_id = "sa-api", description = "Cloud Run api: public API, enqueues analysis tasks, signs live session tickets." }
    worker       = { account_id = "sa-worker", description = "Cloud Run worker: runs analysis jobs from Cloud Tasks, calls ml." }
    ml           = { account_id = "sa-ml1", description = "Cloud Run ml (GPU): no data, Redis, R2 or secret access (D9)." }
    live         = { account_id = "sa-live", description = "Cloud Run live: public WebSocket; no data or secret access at all (rule 10)." }
    task_invoker = { account_id = "sa-task-invoker", description = "OIDC identity Cloud Tasks uses to invoke the private worker." }
    ci           = { account_id = "sa-ci1", description = "CI image push from Tagwuid/backend and Tagwuid/ai (Artifact Registry writer on the repository)." }
  }

  # Project-level roles. Only these two roles may be granted here; the apply
  # identity's projectIamAdmin condition (bootstrap/wif) allows nothing else.
  project_roles = merge(
    {
      "api/cloudsql_client"    = { account = "api", role = "roles/cloudsql.client" }
      "worker/cloudsql_client" = { account = "worker", role = "roles/cloudsql.client" }
    },
    var.grant_project_level_enqueuer ? {
      "api/cloudtasks_enqueuer" = { account = "api", role = "roles/cloudtasks.enqueuer" }
    } : {},
  )

  ci_repositories = var.github_wif_pool_name == null ? [] : var.ci_repositories
}

resource "google_service_account" "this" {
  for_each = local.accounts

  project      = var.project_id
  account_id   = each.value.account_id
  display_name = "sa-${replace(each.key, "_", "-")}"
  description  = each.value.description
}

resource "google_project_iam_member" "this" {
  for_each = local.project_roles

  project = var.project_id
  role    = each.value.role
  member  = google_service_account.this[each.value.account].member
}

# api creates Cloud Tasks with an OIDC token for sa-task-invoker, which needs
# iam.serviceAccounts.actAs on that account (and only that account).
resource "google_service_account_iam_member" "api_acts_as_task_invoker" {
  service_account_id = google_service_account.this["task_invoker"].name
  role               = "roles/iam.serviceAccountUser"
  member             = google_service_account.this["api"].member
}

# backend and ai workflows impersonate sa-ci through the WIF pool (Z5).
resource "google_service_account_iam_member" "ci_wif" {
  for_each = toset(local.ci_repositories)

  service_account_id = google_service_account.this["ci"].name
  role               = "roles/iam.workloadIdentityUser"
  member             = "principalSet://iam.googleapis.com/${var.github_wif_pool_name}/attribute.repository/${var.github_org}/${each.value}"
}
