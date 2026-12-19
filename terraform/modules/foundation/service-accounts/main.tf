resource "google_service_account" "api" {
  project      = var.project_id
  account_id   = "tajweed-api"
  display_name = "Tajweed API"
  description  = "Service identity for the Tajweed API."
}

resource "google_service_account" "worker" {
  project      = var.project_id
  account_id   = "tajweed-worker"
  display_name = "Tajweed Worker"
  description  = "Service identity for the Tajweed background worker."
}
