mock_provider "google" {}

run "secret_matrix" {
  variables {
    project_id                   = "tagwuid-dev"
    api_service_account_email    = "sa-api@tagwuid-dev.iam.gserviceaccount.com"
    worker_service_account_email = "sa-worker@tagwuid-dev.iam.gserviceaccount.com"
  }

  assert {
    condition     = google_secret_manager_secret.database_url.secret_id == "DATABASE_URL"
    error_message = "DATABASE_URL secret name is required."
  }

  assert {
    condition     = google_secret_manager_secret.redis_auth.secret_id == "REDIS_AUTH"
    error_message = "REDIS_AUTH secret name is required."
  }

  assert {
    condition     = google_secret_manager_secret.redis_ca.secret_id == "REDIS_CA"
    error_message = "REDIS_CA secret name is required."
  }

  assert {
    condition     = google_secret_manager_secret.ticket_signing_key.secret_id == "TICKET_SIGNING_KEY"
    error_message = "TICKET_SIGNING_KEY secret name is required."
  }

  assert {
    condition     = google_secret_manager_secret.ticket_signing_key.labels.app == "tagwuid"
    error_message = "Secret labels must include app=tagwuid."
  }

  assert {
    condition     = google_secret_manager_secret_iam_member.ticket_signing_key_access["serviceAccount:sa-api@tagwuid-dev.iam.gserviceaccount.com"].role == "roles/secretmanager.secretAccessor"
    error_message = "Only sa-api may receive the ticket private-key accessor binding."
  }

  assert {
    condition     = google_secret_manager_secret.r2_access_key_id.secret_id == "R2_ACCESS_KEY_ID"
    error_message = "R2_ACCESS_KEY_ID secret name is required."
  }

  assert {
    condition     = google_secret_manager_secret.r2_secret_access_key.secret_id == "R2_SECRET_ACCESS_KEY"
    error_message = "R2_SECRET_ACCESS_KEY secret name is required."
  }
}
