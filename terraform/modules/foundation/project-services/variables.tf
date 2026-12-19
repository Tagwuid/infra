variable "project_id" {
  description = "GCP project in which APIs are enabled."
  type        = string

  validation {
    condition     = can(regex("^tagwuid-(dev|prod)$", var.project_id))
    error_message = "project_id must follow tagwuid-<env>."
  }
}

variable "enabled_services" {
  description = "GCP APIs required by Tagwuid foundation, data, compute, and automation modules."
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
    "billingbudgets.googleapis.com"
  ]

  validation {
    condition     = alltrue([for service in var.enabled_services : endswith(service, ".googleapis.com")])
    error_message = "Each enabled API must be a fully qualified *.googleapis.com service name."
  }
}
