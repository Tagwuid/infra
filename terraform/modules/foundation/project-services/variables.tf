variable "project_id" {
  description = "GCP project ID (tagwuid-<env>, optionally with the suffix allowed by decision D2)."
  type        = string

  validation {
    condition     = can(regex("^tagwuid-(dev|prod)(-[a-z0-9]+)?$", var.project_id)) && length(var.project_id) <= 30
    error_message = "project_id must be tagwuid-dev or tagwuid-prod, optionally followed by -<suffix>, at most 30 characters."
  }
}

variable "enabled_services" {
  description = "APIs to enable. serviceusage and cloudresourcemanager must already be enabled by hand once (see README)."
  type        = set(string)
  default = [
    "serviceusage.googleapis.com",
    "cloudresourcemanager.googleapis.com",
    "iam.googleapis.com",
    "iamcredentials.googleapis.com",
    "sts.googleapis.com",
    "compute.googleapis.com",
    "servicenetworking.googleapis.com",
    "run.googleapis.com",
    "artifactregistry.googleapis.com",
    "secretmanager.googleapis.com",
    "sqladmin.googleapis.com",
    "redis.googleapis.com",
    "cloudtasks.googleapis.com",
    "monitoring.googleapis.com",
    "logging.googleapis.com",
    "storage.googleapis.com",
    "cloudbilling.googleapis.com",
    "billingbudgets.googleapis.com",
  ]

  validation {
    condition     = alltrue([for s in var.enabled_services : can(regex("^[a-z0-9-]+\\.googleapis\\.com$", s))])
    error_message = "Each entry must be a fully qualified API name such as run.googleapis.com."
  }

  validation {
    condition     = length(setsubtract(["serviceusage.googleapis.com", "cloudresourcemanager.googleapis.com"], var.enabled_services)) == 0
    error_message = "enabled_services must keep serviceusage and cloudresourcemanager, which Terraform itself needs."
  }
}
