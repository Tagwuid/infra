variable "project_id" {
  description = "GCP project that owns the Terraform state bucket."
  type        = string

  validation {
    condition     = var.project_id == "tagwuid-dev"
    error_message = "This bootstrap module supports the dev project tagwuid-dev."
  }
}

variable "region" {
  description = "GCS bucket location."
  type        = string
  default     = "europe-west1"

  validation {
    condition     = var.region == "europe-west1"
    error_message = "The bootstrap bucket must use the agreed region europe-west1."
  }
}

variable "bucket_name" {
  description = "Globally unique GCS Terraform state bucket name."
  type        = string
  default     = "tagwuid-dev-tfstate"
}

variable "noncurrent_version_days" {
  description = "Days before deleting old noncurrent object versions."
  type        = number
  default     = 30

  validation {
    condition     = var.noncurrent_version_days >= 1
    error_message = "noncurrent_version_days must be at least 1."
  }
}
