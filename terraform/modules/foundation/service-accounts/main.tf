resource "google_service_account" "api" {
  project      = var.project_id
  account_id   = "sa-api"
  display_name = "sa-api"
  description  = "Service identity for the Tagwuid API."
}

resource "google_service_account" "worker" {
  project      = var.project_id
  account_id   = "sa-worker"
  display_name = "sa-worker"
  description  = "Service identity for the Tagwuid Worker."
}

resource "google_service_account" "ml" {
  project      = var.project_id
  account_id   = "sa-ml1"
  display_name = "sa-ml"
  description  = "Service identity for the Tagwuid ML service."
}

resource "google_service_account" "live" {
  project      = var.project_id
  account_id   = "sa-live"
  display_name = "sa-live"
  description  = "Service identity for the Tagwuid live service."
}

resource "google_service_account" "task_invoker" {
  project      = var.project_id
  account_id   = "sa-task-invoker"
  display_name = "sa-task-invoker"
  description  = "Identity used by Cloud Tasks to invoke private Worker services."
}

resource "google_service_account" "ci" {
  project      = var.project_id
  account_id   = "sa-ci1"
  display_name = "sa-ci"
  description  = "Artifact Registry image-push identity. GCP account ID uses sa-ci1 due the six-character minimum."
}

resource "google_project_iam_member" "api_cloudtasks_enqueuer" {
  project = var.project_id
  role    = "roles/cloudtasks.enqueuer"
  member  = "serviceAccount:${google_service_account.api.email}"
}

resource "google_service_account_iam_member" "api_task_invoker_user" {
  service_account_id = "projects/${var.project_id}/serviceAccounts/sa-task-invoker@${var.project_id}.iam.gserviceaccount.com"
  role               = "roles/iam.serviceAccountUser"
  member             = "serviceAccount:${google_service_account.api.email}"
}
