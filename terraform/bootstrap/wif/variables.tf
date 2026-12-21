variable "project_id" {
  description = "GCP project that holds the pool and the Terraform identities (tagwuid-<env>, optional D2 suffix)."
  type        = string

  validation {
    condition     = can(regex("^tagwuid-(dev|prod)(-[a-z0-9]+)?$", var.project_id)) && length(var.project_id) <= 30
    error_message = "project_id must be tagwuid-dev or tagwuid-prod, optionally followed by -<suffix>."
  }
}

variable "github_org" {
  description = "GitHub organization allowed to federate."
  type        = string
  default     = "Tagwuid"
}

variable "github_org_id" {
  description = "Immutable numeric ID of the GitHub organization (GET /orgs/Tagwuid -> id). Guards against a re-created organization with the same name."
  type        = string
  default     = "368919551"

  validation {
    condition     = can(regex("^[0-9]+$", var.github_org_id))
    error_message = "github_org_id must be numeric."
  }
}

variable "allowed_repositories" {
  description = "Repositories of github_org whose workflows may exchange tokens at all. live code is in ai (D6), so there is no separate live repository."
  type        = list(string)
  default     = ["infra", "backend", "ai"]

  validation {
    condition     = length(var.allowed_repositories) > 0 && alltrue([for r in var.allowed_repositories : can(regex("^[A-Za-z0-9_.-]+$", r))])
    error_message = "allowed_repositories must be repository names without the organization."
  }
}

variable "terraform_repository" {
  description = "The only repository allowed to use the Terraform plan and apply identities."
  type        = string
  default     = "infra"
}

variable "apply_environment" {
  description = "GitHub Environment the apply job must run in."
  type        = string
  default     = "dev"

  validation {
    condition     = contains(["dev", "prod"], var.apply_environment)
    error_message = "apply_environment must be dev or prod."
  }
}

variable "pool_id" {
  description = "Workload identity pool ID."
  type        = string
  default     = "tagwuid-github"
}

variable "provider_id" {
  description = "Workload identity pool provider ID."
  type        = string
  default     = "github"
}

variable "state_bucket_name" {
  description = "Terraform state bucket. null means <project_id>-tfstate, as created by bootstrap/state-bucket."
  type        = string
  default     = null
}

variable "base_plan_roles" {
  description = "Read-only project roles for sa-terraform-plan, covering refresh of every module in main. No role here may read secret payloads or write anything."
  type        = list(string)
  default = [
    "roles/browser",                         # project metadata
    "roles/serviceusage.serviceUsageViewer", # project-services
    "roles/compute.networkViewer",           # network, subnet, reserved ranges
    "roles/servicenetworking.viewer",        # private service access connection
    "roles/iam.serviceAccountViewer",        # service accounts
    "roles/iam.securityReviewer",            # getIamPolicy on project, SAs, secrets, registry
    "roles/secretmanager.viewer",            # secret metadata only, never payloads
    "roles/artifactregistry.reader",         # artifact-registry
    "roles/cloudsql.viewer",                 # cloud-sql
    "roles/redis.viewer",                    # redis
  ]

  validation {
    condition     = alltrue([for r in var.base_plan_roles : !can(regex("(?i)(admin|editor|writer|owner|accessor|secretVersion|user$|^roles/viewer$)", r))])
    error_message = "Plan roles must be read-only: no admin, editor, writer, owner, accessor, user or primitive viewer roles."
  }
}

variable "pending_plan_roles" {
  description = "Read-only roles for modules not yet merged (H2 Cloud Run, A5 Cloud Tasks)."
  type        = list(string)
  default     = ["roles/run.viewer", "roles/cloudtasks.viewer"]

  validation {
    condition     = alltrue([for r in var.pending_plan_roles : !can(regex("(?i)(admin|editor|writer|owner|accessor|user$|^roles/viewer$)", r))])
    error_message = "Plan roles must be read-only."
  }
}

variable "base_apply_roles" {
  description = "Project roles for sa-terraform-apply, one per resource family managed in main and the foundation modules."
  type        = list(string)
  default = [
    "roles/serviceusage.serviceUsageAdmin",  # google_project_service
    "roles/compute.networkAdmin",            # VPC, subnet, global addresses, peering
    "roles/servicenetworking.networksAdmin", # google_service_networking_connection
    "roles/iam.serviceAccountAdmin",         # service accounts and SA-level IAM
    "roles/secretmanager.admin",             # secrets, secret IAM, Redis AUTH version (A3)
    "roles/artifactregistry.admin",          # repository and repository IAM
    "roles/cloudsql.admin",                  # Cloud SQL instance and database
    "roles/redis.admin",                     # Memorystore
  ]

  validation {
    condition     = alltrue([for r in var.base_apply_roles : !contains(["roles/owner", "roles/editor", "roles/viewer"], r)])
    error_message = "Primitive roles are not allowed."
  }
}

variable "pending_apply_roles" {
  description = "Apply roles for modules not yet merged: H2 (run.admin + actAs runtime SAs), A5 (Cloud Tasks queue and its IAM)."
  type        = list(string)
  default = [
    "roles/run.admin",
    "roles/iam.serviceAccountUser",
    "roles/cloudtasks.admin",
  ]

  validation {
    condition     = alltrue([for r in var.pending_apply_roles : !contains(["roles/owner", "roles/editor", "roles/viewer"], r)])
    error_message = "Primitive roles are not allowed."
  }
}

variable "enable_pending_module_roles" {
  description = "Grant the roles for Cloud Run (H2) and Cloud Tasks (A5)."
  type        = bool
  default     = true
}

variable "enable_monitoring_roles" {
  description = "Grant the monitoring roles for A6/A7."
  type        = bool
  default     = false
}

variable "grantable_project_roles" {
  description = "The only project roles sa-terraform-apply may grant or revoke (the project-level roles of the service-accounts module)."
  type        = list(string)
  default     = ["roles/cloudtasks.enqueuer", "roles/cloudsql.client"]

  validation {
    condition     = length(var.grantable_project_roles) > 0 && alltrue([for r in var.grantable_project_roles : !can(regex("(?i)(owner|editor|^roles/viewer$|admin|securityAdmin)", r))])
    error_message = "Grantable roles must not be primitive or administrative."
  }
}
