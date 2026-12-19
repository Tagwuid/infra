output "database_url_secret_id" {
  description = "Full resource ID of DATABASE_URL."
  value       = google_secret_manager_secret.database_url.id
}

output "cloud_sql_db_user_secret_id" {
  description = "Full resource ID of the Cloud SQL database username secret."
  value       = google_secret_manager_secret.cloud_sql_db_user.id
}

output "cloud_sql_db_password_secret_id" {
  description = "Full resource ID of the Cloud SQL database password secret."
  value       = google_secret_manager_secret.cloud_sql_db_password.id
}

output "redis_auth_secret_id" {
  description = "Full resource ID of REDIS_AUTH."
  value       = google_secret_manager_secret.redis_auth.id
}

output "redis_ca_secret_id" {
  description = "Full resource ID of REDIS_CA."
  value       = google_secret_manager_secret.redis_ca.id
}

output "ticket_signing_key_secret_id" {
  description = "Full resource ID of the private TICKET_SIGNING_KEY secret."
  value       = google_secret_manager_secret.ticket_signing_key.id
}

output "r2_access_key_id_secret_id" {
  description = "Full resource ID of R2_ACCESS_KEY_ID."
  value       = google_secret_manager_secret.r2_access_key_id.id
}

output "r2_secret_access_key_secret_id" {
  description = "Full resource ID of R2_SECRET_ACCESS_KEY."
  value       = google_secret_manager_secret.r2_secret_access_key.id
}

output "supabase_url_secret_id" {
  description = "TODO-CONFIRM: full resource ID of SUPABASE_URL."
  value       = google_secret_manager_secret.supabase_url.id
}

output "supabase_anon_key_secret_id" {
  description = "TODO-CONFIRM: full resource ID of SUPABASE_ANON_KEY."
  value       = google_secret_manager_secret.supabase_anon_key.id
}

output "supabase_service_role_key_secret_id" {
  description = "TODO-CONFIRM: full resource ID of SUPABASE_SERVICE_ROLE_KEY."
  value       = google_secret_manager_secret.supabase_service_role_key.id
}

output "push_notification_token_secret_id" {
  description = "TODO-CONFIRM: full resource ID of PUSH_NOTIFICATION_TOKEN."
  value       = google_secret_manager_secret.push_notification_token.id
}