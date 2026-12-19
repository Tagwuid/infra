locals {
  api_worker_accessors = toset([
    "serviceAccount:${var.api_service_account_email}",
    "serviceAccount:${var.worker_service_account_email}",
  ])
}

# ---------- Cloud SQL ----------
resource "google_secret_manager_secret" "cloud_sql_db_user" {
  project   = var.project_id
  secret_id = var.cloud_sql_db_user_secret_id

  replication {
    auto {}
  }
}

resource "google_secret_manager_secret" "cloud_sql_db_password" {
  project   = var.project_id
  secret_id = var.cloud_sql_db_password_secret_id

  replication {
    auto {}
  }
}

resource "google_secret_manager_secret_iam_member" "cloud_sql_db_user_access" {
  for_each  = local.api_worker_accessors
  project   = var.project_id
  secret_id = google_secret_manager_secret.cloud_sql_db_user.id
  role      = "roles/secretmanager.secretAccessor"
  member    = each.value
}

resource "google_secret_manager_secret_iam_member" "cloud_sql_db_password_access" {
  for_each  = local.api_worker_accessors
  project   = var.project_id
  secret_id = google_secret_manager_secret.cloud_sql_db_password.id
  role      = "roles/secretmanager.secretAccessor"
  member    = each.value
}

# ---------- Redis ----------
resource "google_secret_manager_secret" "redis_auth" {
  project   = var.project_id
  secret_id = var.redis_auth_secret_id

  replication {
    auto {}
  }
}

resource "google_secret_manager_secret_iam_member" "redis_auth_access" {
  for_each  = local.api_worker_accessors
  project   = var.project_id
  secret_id = google_secret_manager_secret.redis_auth.id
  role      = "roles/secretmanager.secretAccessor"
  member    = each.value
}

# ---------- R2 ----------
resource "google_secret_manager_secret" "r2_access_key_id" {
  project   = var.project_id
  secret_id = var.r2_access_key_id_secret_id

  replication {
    auto {}
  }
}

resource "google_secret_manager_secret" "r2_secret_access_key" {
  project   = var.project_id
  secret_id = var.r2_secret_access_key_secret_id

  replication {
    auto {}
  }
}

resource "google_secret_manager_secret_iam_member" "r2_access_key_id_access" {
  for_each  = local.api_worker_accessors
  project   = var.project_id
  secret_id = google_secret_manager_secret.r2_access_key_id.id
  role      = "roles/secretmanager.secretAccessor"
  member    = each.value
}

resource "google_secret_manager_secret_iam_member" "r2_secret_access_key_access" {
  for_each  = local.api_worker_accessors
  project   = var.project_id
  secret_id = google_secret_manager_secret.r2_secret_access_key.id
  role      = "roles/secretmanager.secretAccessor"
  member    = each.value
}