locals {
  api_worker_accessors = {
    api    = "serviceAccount:${var.api_service_account_email}"
    worker = "serviceAccount:${var.worker_service_account_email}"
  }

  api_accessors = {
    api = "serviceAccount:${var.api_service_account_email}"
  }

  secret_labels = {
    app        = "tagwuid"
    env        = var.env
    component  = "secret-manager"
    managed_by = "terraform"
  }
}

resource "google_secret_manager_secret" "database_url" {
  project   = var.project_id
  secret_id = var.database_url_secret_id
  labels    = local.secret_labels

  replication {
    auto {}
  }

  lifecycle {
    prevent_destroy = true
  }
}

resource "google_secret_manager_secret_iam_member" "database_url_access" {
  for_each  = local.api_worker_accessors
  project   = var.project_id
  secret_id = google_secret_manager_secret.database_url.id
  role      = "roles/secretmanager.secretAccessor"
  member    = each.value
}

resource "google_secret_manager_secret" "cloud_sql_db_user" {
  project   = var.project_id
  secret_id = var.cloud_sql_db_user_secret_id
  labels    = local.secret_labels

  replication {
    auto {}
  }

  lifecycle {
    prevent_destroy = true
  }
}

resource "google_secret_manager_secret_iam_member" "cloud_sql_db_user_access" {
  for_each  = local.api_worker_accessors
  project   = var.project_id
  secret_id = google_secret_manager_secret.cloud_sql_db_user.id
  role      = "roles/secretmanager.secretAccessor"
  member    = each.value
}

resource "google_secret_manager_secret" "cloud_sql_db_password" {
  project   = var.project_id
  secret_id = var.cloud_sql_db_password_secret_id
  labels    = local.secret_labels

  replication {
    auto {}
  }

  lifecycle {
    prevent_destroy = true
  }
}

resource "google_secret_manager_secret_iam_member" "cloud_sql_db_password_access" {
  for_each  = local.api_worker_accessors
  project   = var.project_id
  secret_id = google_secret_manager_secret.cloud_sql_db_password.id
  role      = "roles/secretmanager.secretAccessor"
  member    = each.value
}

resource "google_secret_manager_secret" "redis_auth" {
  project   = var.project_id
  secret_id = var.redis_auth_secret_id
  labels    = local.secret_labels

  replication {
    auto {}
  }

  lifecycle {
    prevent_destroy = true
  }
}

resource "google_secret_manager_secret_iam_member" "redis_auth_access" {
  for_each  = local.api_worker_accessors
  project   = var.project_id
  secret_id = google_secret_manager_secret.redis_auth.id
  role      = "roles/secretmanager.secretAccessor"
  member    = each.value
}

resource "google_secret_manager_secret" "redis_ca" {
  project   = var.project_id
  secret_id = var.redis_ca_secret_id
  labels    = local.secret_labels

  replication {
    auto {}
  }

  lifecycle {
    prevent_destroy = true
  }
}

resource "google_secret_manager_secret_iam_member" "redis_ca_access" {
  for_each  = local.api_worker_accessors
  project   = var.project_id
  secret_id = google_secret_manager_secret.redis_ca.id
  role      = "roles/secretmanager.secretAccessor"
  member    = each.value
}

resource "google_secret_manager_secret" "ticket_signing_key" {
  project   = var.project_id
  secret_id = var.ticket_signing_key_secret_id
  labels    = local.secret_labels

  replication {
    auto {}
  }

  lifecycle {
    prevent_destroy = true
  }
}

resource "google_secret_manager_secret_iam_member" "ticket_signing_key_access" {
  for_each  = local.api_accessors
  project   = var.project_id
  secret_id = google_secret_manager_secret.ticket_signing_key.id
  role      = "roles/secretmanager.secretAccessor"
  member    = each.value
}

resource "google_secret_manager_secret" "r2_access_key_id" {
  project   = var.project_id
  secret_id = var.r2_access_key_id_secret_id
  labels    = local.secret_labels

  replication {
    auto {}
  }

  lifecycle {
    prevent_destroy = true
  }
}

resource "google_secret_manager_secret_iam_member" "r2_access_key_id_access" {
  for_each  = local.api_worker_accessors
  project   = var.project_id
  secret_id = google_secret_manager_secret.r2_access_key_id.id
  role      = "roles/secretmanager.secretAccessor"
  member    = each.value
}

resource "google_secret_manager_secret" "r2_secret_access_key" {
  project   = var.project_id
  secret_id = var.r2_secret_access_key_secret_id
  labels    = local.secret_labels

  replication {
    auto {}
  }

  lifecycle {
    prevent_destroy = true
  }
}

resource "google_secret_manager_secret_iam_member" "r2_secret_access_key_access" {
  for_each  = local.api_worker_accessors
  project   = var.project_id
  secret_id = google_secret_manager_secret.r2_secret_access_key.id
  role      = "roles/secretmanager.secretAccessor"
  member    = each.value
}

resource "google_secret_manager_secret" "supabase_url" {
  project   = var.project_id
  secret_id = var.supabase_url_secret_id
  labels    = local.secret_labels

  replication {
    auto {}
  }

  lifecycle {
    prevent_destroy = true
  }
}

resource "google_secret_manager_secret_iam_member" "supabase_url_access" {
  for_each  = local.api_accessors
  project   = var.project_id
  secret_id = google_secret_manager_secret.supabase_url.id
  role      = "roles/secretmanager.secretAccessor"
  member    = each.value
}

resource "google_secret_manager_secret" "supabase_anon_key" {
  project   = var.project_id
  secret_id = var.supabase_anon_key_secret_id
  labels    = local.secret_labels

  replication {
    auto {}
  }

  lifecycle {
    prevent_destroy = true
  }
}

resource "google_secret_manager_secret_iam_member" "supabase_anon_key_access" {
  for_each  = local.api_accessors
  project   = var.project_id
  secret_id = google_secret_manager_secret.supabase_anon_key.id
  role      = "roles/secretmanager.secretAccessor"
  member    = each.value
}

resource "google_secret_manager_secret" "supabase_service_role_key" {
  project   = var.project_id
  secret_id = var.supabase_service_role_key_secret_id
  labels    = local.secret_labels

  replication {
    auto {}
  }

  lifecycle {
    prevent_destroy = true
  }
}

resource "google_secret_manager_secret_iam_member" "supabase_service_role_key_access" {
  for_each  = local.api_accessors
  project   = var.project_id
  secret_id = google_secret_manager_secret.supabase_service_role_key.id
  role      = "roles/secretmanager.secretAccessor"
  member    = each.value
}

resource "google_secret_manager_secret" "push_notification_token" {
  project   = var.project_id
  secret_id = var.push_notification_token_secret_id
  labels    = local.secret_labels

  replication {
    auto {}
  }

  lifecycle {
    prevent_destroy = true
  }
}

resource "google_secret_manager_secret_iam_member" "push_notification_token_access" {
  for_each  = local.api_accessors
  project   = var.project_id
  secret_id = google_secret_manager_secret.push_notification_token.id
  role      = "roles/secretmanager.secretAccessor"
  member    = each.value
}