output "cloud_sql_connection_name" {
  description = "Cloud SQL connection name."
  value       = module.cloud_sql.connection_name
}

output "cloud_sql_private_ip" {
  description = "Cloud SQL private IP address."
  value       = module.cloud_sql.private_ip
}

output "database_name" {
  description = "Non-sensitive application database name."
  value       = module.cloud_sql.db_name
}

output "network_id" {
  description = "Dev VPC network self-link."
  value       = module.network.network_id
}

output "api_service_account_email" {
  description = "Email of the dev API service account."
  value       = module.service_accounts.api_email
}

output "worker_service_account_email" {
  description = "Email of the dev Worker service account."
  value       = module.service_accounts.worker_email
}

output "subnet_id" {
  description = "Dev regional subnet self-link."
  value       = module.network.subnet_id
}

output "redis_host" {
  description = "Redis hostname."
  value       = module.redis.host
}

output "redis_port" {
  description = "Redis port."
  value       = module.redis.port
}

output "redis_auth_secret_id" {
  description = "Secret Manager ID containing Redis AUTH."
  value       = module.secrets.redis_auth_secret_id
}

output "cloud_sql_db_user_secret_id" {
  description = "Secret Manager ID for the Cloud SQL username."
  value       = module.secrets.cloud_sql_db_user_secret_id
}

output "cloud_sql_db_password_secret_id" {
  description = "Secret Manager ID for the Cloud SQL password."
  value       = module.secrets.cloud_sql_db_password_secret_id
}

output "r2_private_bucket_name" {
  description = "Private R2 bucket name."
  value       = module.r2.private_bucket_name
}

output "r2_public_bucket_name" {
  description = "Public R2 bucket name."
  value       = module.r2.public_bucket_name
}

output "r2_endpoint" {
  description = "S3-compatible R2 endpoint."
  value       = module.r2.endpoint
}

output "r2_access_key_id_secret_id" {
  description = "Secret Manager ID for the R2 S3 access key ID."
  value       = module.secrets.r2_access_key_id_secret_id
}

output "r2_secret_access_key_secret_id" {
  description = "Secret Manager ID for the R2 S3 secret access key."
  value       = module.secrets.r2_secret_access_key_secret_id
}

output "cdn_url" {
  description = "HTTPS URL for public R2 CDN delivery."
  value       = module.cdn.public_url
}

output "service_account_emails" {
  description = "Map of all Tagwuid service-account emails."
  value       = module.service_accounts.service_account_emails
}

output "database_url_secret_id" {
  description = "Secret Manager ID for DATABASE_URL."
  value       = module.secrets.database_url_secret_id
}

output "redis_ca_secret_id" {
  description = "Secret Manager ID for REDIS_CA."
  value       = module.secrets.redis_ca_secret_id
}

output "ticket_signing_key_secret_id" {
  description = "Secret Manager ID for the private ticket signing key."
  value       = module.secrets.ticket_signing_key_secret_id
}

output "registry_path" {
  description = "Full Artifact Registry repository path prefix."
  value       = module.artifact_registry.registry_path
}
