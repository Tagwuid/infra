variable "project_id" {
  description = "The Google Cloud project where secrets are created."
  type        = string
}

variable "cloud_sql_db_user_secret_id" {
  description = "Secret Manager ID for the Cloud SQL database username."
  type        = string
}

variable "cloud_sql_db_password_secret_id" {
  description = "Secret Manager ID for the Cloud SQL database user's password."
  type        = string
}

variable "redis_auth_secret_id" {
  description = "Secret Manager ID for the Redis AUTH string."
  type        = string
}

variable "api_service_account_email" {
  description = "Email of the API service account that can access the secrets."
  type        = string
}

variable "worker_service_account_email" {
  description = "Email of the Worker service account that can access the secrets."
  type        = string
}

variable "r2_access_key_id_secret_id" {
  description = "Secret Manager ID for the R2 access key ID."
  type        = string
}

variable "r2_secret_access_key_secret_id" {
  description = "Secret Manager ID for the R2 secret access key."
  type        = string
}