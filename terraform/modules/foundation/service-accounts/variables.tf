variable "project_id" {
  description = "GCP project for the service accounts (tagwuid-<env>, optional D2 suffix)."
  type        = string

  validation {
    condition     = can(regex("^tagwuid-(dev|prod)(-[a-z0-9]+)?$", var.project_id)) && length(var.project_id) <= 30
    error_message = "project_id must be tagwuid-dev or tagwuid-prod, optionally followed by -<suffix>."
  }
}

variable "grant_project_level_enqueuer" {
  description = "Grant sa-api roles/cloudtasks.enqueuer on the project (Z7). Set false once the cloud-tasks module (A5) grants it on the queue, so the permission has one owner."
  type        = bool
  default     = true
}

variable "github_wif_pool_name" {
  description = "Output pool_name of terraform/bootstrap/wif (projects/NUMBER/locations/global/workloadIdentityPools/ID). null skips the sa-ci WIF binding."
  type        = string
  default     = null

  validation {
    condition     = var.github_wif_pool_name == null || can(regex("^projects/[0-9]+/locations/global/workloadIdentityPools/[a-z0-9-]+$", var.github_wif_pool_name))
    error_message = "github_wif_pool_name must look like projects/NUMBER/locations/global/workloadIdentityPools/ID."
  }
}

variable "github_org" {
  description = "GitHub organization of the image-building repositories."
  type        = string
  default     = "Tagwuid"
}

variable "ci_repositories" {
  description = "Repositories whose workflows may impersonate sa-ci to push images (D5: backend and ai; live code is in ai, D6)."
  type        = list(string)
  default     = ["backend", "ai"]

  validation {
    condition     = alltrue([for r in var.ci_repositories : contains(["backend", "ai"], r)])
    error_message = "Only backend and ai build images (D5, D6). Add another repository only after a decision in docs/decisions/."
  }
}
