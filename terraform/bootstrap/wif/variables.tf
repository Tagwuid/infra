variable "project_id" {
  description = "GCP project containing the WIF pool and Terraform identities."
  type        = string

  validation {
    condition     = var.project_id == "tagwuid-dev"
    error_message = "This bootstrap module supports the dev project tagwuid-dev."
  }
}

variable "region" {
  description = "Region used in resource naming context; WIF is global."
  type        = string
  default     = "europe-west1"
}

variable "pool_id" {
  description = "WIF pool ID."
  type        = string
  default     = "tagwuid-github"
}

variable "provider_id" {
  description = "WIF OIDC provider ID."
  type        = string
  default     = "github"
}

variable "plan_repo_allowlist" {
  description = "Repositories allowed to obtain read-only plan credentials. Separate live repository is not assumed."
  type        = set(string)
  default     = ["infra", "backend", "ai"]
}

variable "state_bucket_name" {
  description = "GCS bucket containing Terraform state."
  type        = string
  default     = "tagwuid-dev-tfstate"
}
