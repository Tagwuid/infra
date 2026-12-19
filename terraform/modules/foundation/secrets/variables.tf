variable "project_id" {
  description = "GCP project where secrets are created."
  type        = string

  validation {
    condition     = can(regex("^tagwuid-(dev|prod)$", var.project_id))
    error_message = "project_id must follow tagwuid-<env>."
  }
}

variable "env" {
  description = "Environment label value."
  type        = string
  default     = "dev"

  validation {
    condition     = contains(["dev", "prod"], var.env)
    error_message = "env must be dev or prod."
  }
}

variable "database_url_secret_id" {
  description = "Secret Manager name for DATABASE_URL."
  type        = string
  default     = "DATABASE_URL"
}

variable "cloud_sql_db_user_secret_id" {
  description = "Secret Manager name for the legacy Cloud SQL username secret."
  type        = string
  default     = "DB_USERNAME"
}

variable "cloud_sql_db_password_secret_id" {
  description = "Secret Manager name for the legacy Cloud SQL password secret."
  type        = string
  default     = "DB_PASSWORD"
}

variable "redis_auth_secret_id" {
  description = "Secret Manager name for REDIS_AUTH."
  type        = string
  default     = "REDIS_AUTH"
}

variable "redis_ca_secret_id" {
  description = "Secret Manager name for the Redis CA certificate."
  type        = string
  default     = "REDIS_CA"
}

variable "ticket_signing_key_secret_id" {
  description = "Secret Manager name for the private TICKET_SIGNING_KEY read only by sa-api."
  type        = string
  default     = "TICKET_SIGNING_KEY"
}

variable "api_service_account_email" {
  description = "Email of sa-api."
  type        = string
}

variable "worker_service_account_email" {
  description = "Email of sa-worker."
  type        = string
}

variable "r2_access_key_id_secret_id" {
  description = "Secret Manager name for R2_ACCESS_KEY_ID."
  type        = string
  default     = "R2_ACCESS_KEY_ID"
}

variable "r2_secret_access_key_secret_id" {
  description = "Secret Manager name for R2_SECRET_ACCESS_KEY."
  type        = string
  default     = "R2_SECRET_ACCESS_KEY"
}

variable "supabase_url_secret_id" {
  description = "TODO-CONFIRM: Secret Manager name for the Supabase URL."
  type        = string
  default     = "SUPABASE_URL"
}

variable "supabase_anon_key_secret_id" {
  description = "TODO-CONFIRM: Secret Manager name for the Supabase anon key."
  type        = string
  default     = "SUPABASE_ANON_KEY"
}

variable "supabase_service_role_key_secret_id" {
  description = "TODO-CONFIRM: Secret Manager name for the Supabase service-role key."
  type        = string
  default     = "SUPABASE_SERVICE_ROLE_KEY"
}

variable "push_notification_token_secret_id" {
  description = "TODO-CONFIRM: Secret Manager name for the push notification token."
  type        = string
  default     = "PUSH_NOTIFICATION_TOKEN"
}