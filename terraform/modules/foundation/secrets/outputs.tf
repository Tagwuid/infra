output "secret_ids" {
  description = "Secret name => full resource ID (projects/<p>/secrets/<NAME>). Use it for secret_env_vars of cloud-run-service."
  value       = { for name, s in google_secret_manager_secret.this : name => s.id }
}

output "secret_names" {
  description = "Secret name => short secret ID (same as the env var name)."
  value       = { for name, s in google_secret_manager_secret.this : name => s.secret_id }
}

# Individual outputs keep the interface from main and the redis module input.

output "database_url_secret_id" {
  description = "Full resource ID of DATABASE_URL."
  value       = google_secret_manager_secret.this["DATABASE_URL"].id
}

output "cloud_sql_db_user_secret_id" {
  description = "Full resource ID of DB_USERNAME (null if removed)."
  value       = try(google_secret_manager_secret.this["DB_USERNAME"].id, null)
}

output "cloud_sql_db_password_secret_id" {
  description = "Full resource ID of DB_PASSWORD (null if removed)."
  value       = try(google_secret_manager_secret.this["DB_PASSWORD"].id, null)
}

output "redis_auth_secret_id" {
  description = "Full resource ID of REDIS_AUTH (input auth_secret_id of the redis module)."
  value       = google_secret_manager_secret.this["REDIS_AUTH"].id
}

output "redis_ca_secret_id" {
  description = "Full resource ID of REDIS_CA (null if removed)."
  value       = try(google_secret_manager_secret.this["REDIS_CA"].id, null)
}

output "ticket_signing_key_secret_id" {
  description = "Full resource ID of TICKET_SIGNING_KEY (api only)."
  value       = google_secret_manager_secret.this["TICKET_SIGNING_KEY"].id
}

output "r2_access_key_id_secret_id" {
  description = "Full resource ID of R2_ACCESS_KEY_ID."
  value       = google_secret_manager_secret.this["R2_ACCESS_KEY_ID"].id
}

output "r2_secret_access_key_secret_id" {
  description = "Full resource ID of R2_SECRET_ACCESS_KEY."
  value       = google_secret_manager_secret.this["R2_SECRET_ACCESS_KEY"].id
}
