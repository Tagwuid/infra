variable "project_id" {
  description = "Google Cloud project ID for the dev environment."
  type        = string
}

variable "region" {
  description = "Google Cloud region for dev resources."
  type        = string
  default     = "europe-west1"
}

variable "network_name" {
  description = "Name for the dev VPC."
  type        = string
  default     = "tagwuid-dev-vpc"
}

variable "subnet_name" {
  description = "Name for the dev regional subnet."
  type        = string
  default     = "tagwuid-dev-subnet"
}

variable "subnet_cidr" {
  description = "Non-overlapping IPv4 range for the dev subnet."
  type        = string
  default     = "10.10.0.0/24"
}

variable "private_services_range_name" {
  description = "Name for the dev Private Service Access range."
  type        = string
  default     = "tagwuid-dev-private-services"
}

variable "private_services_prefix_length" {
  description = "Prefix length for the dev Private Service Access range."
  type        = number
  default     = 24
}

variable "cloud_sql_instance_name" {
  description = "Base name for the dev Cloud SQL instance."
  type        = string
  default     = "tajweed-dev-postgres"
}

variable "cloud_sql_tier" {
  description = "Supported Cloud SQL machine tier for the selected region."
  type        = string
}

variable "database_name" {
  description = "Non-sensitive name for the application database."
  type        = string
  default     = "tajweed"
}

variable "cloud_sql_disk_size_gb" {
  description = "Initial Cloud SQL disk size."
  type        = number
  default     = 10
}

variable "redis_name" {
  description = "Dev Memorystore instance name."
  type        = string
  default     = "tajweed-dev-redis"
}

variable "cloud_sql_db_user_secret_id" {
  description = "Secret Manager ID for the Cloud SQL username."
  type        = string
  default     = "tajweed-dev-cloud-sql-db-user"
}

variable "cloud_sql_db_password_secret_id" {
  description = "Secret Manager ID for the Cloud SQL password."
  type        = string
  default     = "tajweed-dev-cloud-sql-db-password"
}

variable "redis_auth_secret_id" {
  description = "Secret Manager ID for Redis AUTH."
  type        = string
  default     = "tajweed-dev-redis-auth"
}

variable "r2_access_key_id_secret_id" {
  description = "Secret Manager ID for the R2 S3 access key ID."
  type        = string
  default     = "tajweed-dev-r2-access-key-id"
}

variable "r2_secret_access_key_secret_id" {
  description = "Secret Manager ID for the R2 S3 secret access key."
  type        = string
  default     = "tajweed-dev-r2-secret-access-key"
}

variable "cloudflare_account_id" {
  description = "Cloudflare account ID containing the R2 buckets."
  type        = string
}

variable "cdn_zone_id" {
  description = "Cloudflare zone ID for the CDN custom domain."
  type        = string

  validation {
    condition     = can(regex("^[0-9a-fA-F]{32}$", var.cdn_zone_id))
    error_message = "cdn_zone_id must be the 32-character hexadecimal Zone ID from Cloudflare."
  }
}

variable "cdn_domain" {
  description = "Custom domain for the public R2 bucket; this dev environment uses cdn.tagwuid.app."
  type        = string

  validation {
    condition     = lower(var.cdn_domain) == "cdn.tagwuid.app" || lower(var.cdn_domain) == "cdn.example.com"
    error_message = "cdn_domain must be cdn.tagwuid.app for dev or cdn.example.com for the example template."
  }
}

variable "r2_private_bucket_name" {
  description = "Globally unique name for the private dev R2 bucket."
  type        = string
}

variable "r2_public_bucket_name" {
  description = "Globally unique name for the public dev R2 bucket."
  type        = string
}

variable "r2_jurisdiction" {
  description = "R2 bucket jurisdiction."
  type        = string
  default     = "default"
}

variable "r2_location" {
  description = "R2 bucket location hint."
  type        = string
  default     = "weur"
}

variable "r2_storage_class" {
  description = "Storage class for new R2 objects."
  type        = string
  default     = "Standard"
}

variable "r2_private_lifecycle_enabled" {
  description = "Whether to create the private bucket lifecycle rule."
  type        = bool
  default     = false
}

variable "r2_private_lifecycle_rule_enabled" {
  description = "Whether the private bucket lifecycle rule is active when created."
  type        = bool
  default     = true
}

variable "r2_private_retention_days" {
  description = "Days before private bucket objects are deleted."
  type        = number
  default     = 30
}

variable "r2_public_lifecycle_enabled" {
  description = "Whether to create the public bucket lifecycle rule."
  type        = bool
  default     = false
}

variable "r2_public_lifecycle_rule_enabled" {
  description = "Whether the public bucket lifecycle rule is active when created."
  type        = bool
  default     = true
}

variable "r2_public_retention_days" {
  description = "Days before public bucket objects are deleted."
  type        = number
  default     = 365
}

variable "database_url_secret_id" {
  description = "Secret Manager name for DATABASE_URL."
  type        = string
  default     = "DATABASE_URL"
}

variable "redis_ca_secret_id" {
  description = "Secret Manager name for REDIS_CA."
  type        = string
  default     = "REDIS_CA"
}

variable "ticket_signing_key_secret_id" {
  description = "Secret Manager name for the private TICKET_SIGNING_KEY."
  type        = string
  default     = "TICKET_SIGNING_KEY"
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

variable "ticket_public_key" {
  description = "TODO-CONFIRM: public ticket-verification key passed to the live Cloud Run service."
  type        = string
  default     = ""
  sensitive   = false
}

variable "live_url" {
  description = "TODO-CONFIRM: live service URL passed to api after Hager H6 exists."
  type        = string
  default     = ""
}
