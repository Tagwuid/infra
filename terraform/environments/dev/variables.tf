# ---------------------------------------------------------------- project

variable "project_id" {
  description = "Dev project ID (tagwuid-dev, or with the suffix allowed by D2). CI: GitHub variable GCP_PROJECT_ID."
  type        = string

  validation {
    condition     = can(regex("^tagwuid-dev(-[a-z0-9]+)?$", var.project_id))
    error_message = "project_id must be tagwuid-dev, optionally followed by -<suffix> (D2)."
  }
}

variable "region" {
  description = "Region of every GCP resource: europe-west1 (D1) or the fallback europe-west4."
  type        = string
  default     = "europe-west1"

  validation {
    condition     = contains(["europe-west1", "europe-west4"], var.region)
    error_message = "region must be europe-west1 (D1) or the fallback europe-west4."
  }
}

variable "state_bucket" {
  description = "Terraform state bucket, used to read the bootstrap/wif outputs. null means <project_id>-tfstate. CI: GitHub variable TF_STATE_BUCKET."
  type        = string
  default     = null
}

# ---------------------------------------------------------------- network
# Names are already applied in dev; renaming replaces the VPC and, through it,
# Cloud SQL and Redis (docs/decisions/naming-audit.md, category c).

variable "network_name" {
  description = "VPC name."
  type        = string
  default     = "tagwuid-dev-vpc"
}

variable "subnet_name" {
  description = "Subnet name."
  type        = string
  default     = "tagwuid-dev-subnet"
}

variable "subnet_cidr" {
  description = "Subnet range (RFC 1918, /20-/26); must not overlap other connected networks."
  type        = string
  default     = "10.10.0.0/24"
}

variable "private_services_range_name" {
  description = "Name of the first private service access range."
  type        = string
  default     = "tagwuid-dev-private-services"
}

variable "private_services_prefix_length" {
  description = "Size of the second private service access range."
  type        = number
  default     = 24
}

# ---------------------------------------------------------------- data (values decided in A1)

variable "cloud_sql_instance_name" {
  description = "Cloud SQL instance base name (the module appends a random suffix). Plan 6.2 says \"db\"; kept as applied (naming audit, category c)."
  type        = string
  default     = "tajweed-dev-postgres"
}

variable "cloud_sql_tier" {
  description = "Cloud SQL machine tier (docs/decisions/cloud-sql.md)."
  type        = string
  default     = "db-custom-1-3840"

  validation {
    condition     = can(regex("^db-(custom-[0-9]+-[0-9]+|[a-z0-9-]+)$", var.cloud_sql_tier))
    error_message = "cloud_sql_tier must be a Cloud SQL tier such as db-custom-1-3840."
  }
}

variable "database_name" {
  description = "Application database name. Plan 6.2 says \"tagwuid\"; kept as applied (naming audit, category c)."
  type        = string
  default     = "tajweed"
}

variable "cloud_sql_disk_size_gb" {
  description = "Initial Cloud SQL disk size (auto-resize is on)."
  type        = number
  default     = 10

  validation {
    condition     = var.cloud_sql_disk_size_gb >= 10
    error_message = "cloud_sql_disk_size_gb must be at least 10."
  }
}

variable "redis_name" {
  description = "Memorystore instance name. Plan 6.2 says \"cache\"; kept as applied (naming audit, category c)."
  type        = string
  default     = "tajweed-dev-redis"
}

# ---------------------------------------------------------------- Cloudflare
# Account and zone IDs are secrets in CI (masked in public logs) and sensitive
# here so Terraform never prints them. Never commit their values.

variable "cloudflare_account_id" {
  description = "Cloudflare account ID that owns R2. CI: secret CLOUDFLARE_ACCOUNT_ID."
  type        = string
  sensitive   = true

  validation {
    condition     = can(regex("^[0-9a-f]{32}$", var.cloudflare_account_id))
    error_message = "cloudflare_account_id must be the 32-character hexadecimal account ID."
  }
}

variable "cdn_zone_id" {
  description = "Cloudflare zone ID of tagwuid.app. CI: secret CLOUDFLARE_ZONE_ID."
  type        = string
  sensitive   = true

  validation {
    condition     = can(regex("^[0-9a-fA-F]{32}$", var.cdn_zone_id))
    error_message = "cdn_zone_id must be the 32-character hexadecimal zone ID."
  }
}

variable "cdn_domain" {
  description = "Custom domain of the public R2 bucket (docs/decisions/domain.md)."
  type        = string
  default     = "cdn.tagwuid.app"

  validation {
    condition     = contains(["cdn.tagwuid.app", "cdn.example.com"], lower(var.cdn_domain))
    error_message = "cdn_domain must be cdn.tagwuid.app (dev) or cdn.example.com (tests)."
  }
}

variable "r2_private_bucket_name" {
  description = "Private R2 bucket (recordings). TODO-CONFIRM: plan 6.2 names it tagwuid-dev-recordings; the applied name is kept until the team decides."
  type        = string
  default     = "tagwuid-dev-private-audio"

  validation {
    condition     = can(regex("^tagwuid-dev-[a-z0-9-]+$", var.r2_private_bucket_name))
    error_message = "R2 bucket names follow tagwuid-<env>-<purpose> (rule 6.2)."
  }
}

variable "r2_public_bucket_name" {
  description = "Public R2 bucket behind the CDN. TODO-CONFIRM: plan 6.2 names it tagwuid-dev-public; the applied name is kept until the team decides."
  type        = string
  default     = "tagwuid-dev-public-assets"

  validation {
    condition     = can(regex("^tagwuid-dev-[a-z0-9-]+$", var.r2_public_bucket_name))
    error_message = "R2 bucket names follow tagwuid-<env>-<purpose> (rule 6.2)."
  }
}

variable "r2_jurisdiction" {
  description = "R2 jurisdiction (cannot change after creation)."
  type        = string
  default     = "default"
}

variable "r2_location" {
  description = "R2 location hint, Europe (D1)."
  type        = string
  default     = "weur"
}

variable "r2_storage_class" {
  description = "Storage class for new R2 objects."
  type        = string
  default     = "Standard"
}

variable "r2_private_lifecycle_enabled" {
  description = "Create the private bucket deletion lifecycle."
  type        = bool
  default     = false
}

variable "r2_private_lifecycle_rule_enabled" {
  description = "Whether the private lifecycle rule is active when created."
  type        = bool
  default     = true
}

variable "r2_private_retention_days" {
  description = "Days before private objects are deleted."
  type        = number
  default     = 30
}

variable "r2_public_lifecycle_enabled" {
  description = "Create the public bucket deletion lifecycle."
  type        = bool
  default     = false
}

variable "r2_public_lifecycle_rule_enabled" {
  description = "Whether the public lifecycle rule is active when created."
  type        = bool
  default     = true
}

variable "r2_public_retention_days" {
  description = "Days before public objects are deleted."
  type        = number
  default     = 365
}
