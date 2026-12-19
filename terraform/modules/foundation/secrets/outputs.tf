output "cloud_sql_db_user_secret_id" {
  description = "Full resource ID of the Cloud SQL database username secret."
  value       = google_secret_manager_secret.cloud_sql_db_user.id
}

output "cloud_sql_db_password_secret_id" {
  description = "Full resource ID of the Cloud SQL database password secret."
  value       = google_secret_manager_secret.cloud_sql_db_password.id
}

output "redis_auth_secret_id" {
  description = "Full resource ID of the Redis AUTH string secret."
  value       = google_secret_manager_secret.redis_auth.id
}

output "r2_access_key_id_secret_id" {
  value = google_secret_manager_secret.r2_access_key_id.id
}

output "r2_secret_access_key_secret_id" {
  value = google_secret_manager_secret.r2_secret_access_key.id
}