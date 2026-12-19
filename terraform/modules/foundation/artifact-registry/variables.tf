variable "project_id" {
  description = "GCP project for the Artifact Registry repository."
  type        = string
}

variable "region" {
  description = "Artifact Registry region."
  type        = string
  default     = "europe-west1"
}

variable "ci_service_account_email" {
  description = "Email of sa-ci (GCP account ID sa-ci1)."
  type        = string
}

variable "keep_tagged_versions" {
  description = "Number of most-recent tagged image versions to retain."
  type        = number
  default     = 30

  validation {
    condition     = var.keep_tagged_versions >= 1
    error_message = "keep_tagged_versions must be at least 1."
  }
}
