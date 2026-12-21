# Outputs kept from main (same names) plus the foundation outputs other owners need.

output "network_id" {
  description = "Dev VPC ID."
  value       = module.network.network_id
}

output "subnet_id" {
  description = "Dev subnet self-link."
  value       = module.network.subnet_id
}

output "api_service_account_email" {
  description = "Email of sa-api."
  value       = module.service_accounts.api_email
}

output "worker_service_account_email" {
  description = "Email of sa-worker."
  value       = module.service_accounts.worker_email
}

output "service_account_emails" {
  description = "Logical name => service account email."
  value       = module.service_accounts.service_account_emails
}

output "secret_ids" {
  description = "Secret name => full Secret Manager ID."
  value       = module.secrets.secret_ids
}

output "database_url_secret_id" {
  description = "Secret Manager ID of DATABASE_URL."
  value       = module.secrets.database_url_secret_id
}

output "cloud_sql_db_user_secret_id" {
  description = "Secret Manager ID of DB_USERNAME."
  value       = module.secrets.cloud_sql_db_user_secret_id
}

output "cloud_sql_db_password_secret_id" {
  description = "Secret Manager ID of DB_PASSWORD."
  value       = module.secrets.cloud_sql_db_password_secret_id
}

output "redis_auth_secret_id" {
  description = "Secret Manager ID of REDIS_AUTH."
  value       = module.secrets.redis_auth_secret_id
}

output "redis_ca_secret_id" {
  description = "Secret Manager ID of REDIS_CA."
  value       = module.secrets.redis_ca_secret_id
}

output "ticket_signing_key_secret_id" {
  description = "Secret Manager ID of TICKET_SIGNING_KEY (api only)."
  value       = module.secrets.ticket_signing_key_secret_id
}

output "r2_access_key_id_secret_id" {
  description = "Secret Manager ID of R2_ACCESS_KEY_ID."
  value       = module.secrets.r2_access_key_id_secret_id
}

output "r2_secret_access_key_secret_id" {
  description = "Secret Manager ID of R2_SECRET_ACCESS_KEY."
  value       = module.secrets.r2_secret_access_key_secret_id
}

output "registry_path" {
  description = "Artifact Registry path prefix."
  value       = module.artifact_registry.registry_path
}

output "image_repositories" {
  description = "Image name => path without tag (backend, ai, live)."
  value       = module.artifact_registry.image_repositories
}

output "cloud_sql_connection_name" {
  description = "Cloud SQL connection name."
  value       = module.cloud_sql.connection_name
}

output "cloud_sql_private_ip" {
  description = "Cloud SQL private IP."
  value       = module.cloud_sql.private_ip
}

output "database_name" {
  description = "Application database name."
  value       = module.cloud_sql.db_name
}

output "redis_host" {
  description = "Redis host (private)."
  value       = module.redis.host
}

output "redis_port" {
  description = "Redis port."
  value       = module.redis.port
}

output "r2_private_bucket_name" {
  description = "Private R2 bucket."
  value       = module.r2.private_bucket_name
}

output "r2_public_bucket_name" {
  description = "Public R2 bucket."
  value       = module.r2.public_bucket_name
}

output "r2_endpoint" {
  description = "S3 endpoint of R2. Sensitive because it contains the Cloudflare account ID."
  value       = module.r2.endpoint
  sensitive   = true
}

output "cdn_url" {
  description = "HTTPS URL of the public bucket."
  value       = module.cdn.public_url
}
