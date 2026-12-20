variable "project_id" {
  description = "GCP project for the repository (tagwuid-<env>, optional D2 suffix)."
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
  description = "Repository region: europe-west1 (D1) or the fallback europe-west4. Keep it in the Cloud Run region."
  type        = string
  default     = "europe-west1"

  validation {
    condition     = contains(["europe-west1", "europe-west4"], var.region)
    error_message = "region must be europe-west1 (D1) or the fallback europe-west4."
  }
}

variable "ci_service_account_email" {
  description = "Email of the CI image-push account (service-accounts output ci_email). Never hardcode it."
  type        = string

  validation {
    condition     = can(regex("^[a-z][a-z0-9-]{4,28}[a-z0-9]@[a-z0-9-]+\\.iam\\.gserviceaccount\\.com$", var.ci_service_account_email))
    error_message = "ci_service_account_email must be a service account email."
  }
}

variable "keep_tagged_versions" {
  description = "Number of most recent tagged versions kept per image by the cleanup policy (rollback window)."
  type        = number
  default     = 30

  validation {
    condition     = var.keep_tagged_versions >= 5
    error_message = "Keep at least 5 tagged versions so rollback stays possible."
  }
}
