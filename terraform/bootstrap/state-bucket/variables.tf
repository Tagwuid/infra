variable "project_id" {
  description = "GCP project that owns the Terraform state bucket (tagwuid-<env>, optional D2 suffix)."
  type        = string

  validation {
    condition     = can(regex("^tagwuid-(dev|prod)(-[a-z0-9]+)?$", var.project_id)) && length(var.project_id) <= 30
    error_message = "project_id must be tagwuid-dev or tagwuid-prod, optionally followed by -<suffix>."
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

variable "region" {
  description = "Bucket location: the agreed region (D1) or its documented fallback."
  type        = string
  default     = "europe-west1"

  validation {
    condition     = contains(["europe-west1", "europe-west4"], var.region)
    error_message = "region must be europe-west1 (D1) or the fallback europe-west4."
  }
}

variable "bucket_name" {
  description = "Override for the bucket name. null means <project_id>-tfstate (naming rule 6.2)."
  type        = string
  default     = null

  validation {
    condition     = var.bucket_name == null || can(regex("^[a-z0-9][a-z0-9-]{1,61}[a-z0-9]$", var.bucket_name))
    error_message = "bucket_name must be 3-63 lowercase letters, digits or hyphens."
  }
}

variable "noncurrent_version_days" {
  description = "Days an old (noncurrent) state version is kept before deletion."
  type        = number
  default     = 30

  validation {
    condition     = var.noncurrent_version_days >= 7
    error_message = "Keep old state versions for at least 7 days."
  }
}

variable "max_noncurrent_versions" {
  description = "Maximum number of old versions kept per state object."
  type        = number
  default     = 50

  validation {
    condition     = var.max_noncurrent_versions >= 5
    error_message = "Keep at least 5 old versions per state object."
  }
}
