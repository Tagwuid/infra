locals {
  github_subject_prefix = "principalSet://iam.googleapis.com/${google_iam_workload_identity_pool.main.name}/attribute.repository"

  apply_roles = toset([
    "roles/viewer",
    "roles/compute.networkAdmin",
    "roles/compute.securityAdmin",
    "roles/servicenetworking.networksAdmin",
    "roles/iam.serviceAccountAdmin",
    "roles/iam.serviceAccountUser",
    "roles/secretmanager.admin",
    "roles/cloudsql.admin",
    "roles/redis.admin",
    "roles/cloudtasks.admin",
    "roles/run.admin",
    "roles/artifactregistry.admin",
    "roles/storage.admin",
    "roles/monitoring.admin",
    "roles/logging.admin",
  ])
}

resource "google_iam_workload_identity_pool" "main" {
  project                   = var.project_id
  workload_identity_pool_id = var.pool_id
  display_name              = "Tagwuid GitHub Actions"
  description               = "OIDC federation for Tagwuid GitHub workflows."
}

resource "google_iam_workload_identity_pool_provider" "github" {
  project                            = var.project_id
  workload_identity_pool_id          = google_iam_workload_identity_pool.main.workload_identity_pool_id
  workload_identity_pool_provider_id = var.provider_id
  display_name                       = "GitHub"

  attribute_mapping = {
    "google.subject"        = "assertion.sub"
    "attribute.repository"  = "assertion.repository"
    "attribute.ref"         = "assertion.ref"
    "attribute.environment" = "assertion.environment"
    "attribute.actor"       = "assertion.actor"
  }

  attribute_condition = "assertion.repository_owner == 'Tagwuid'"

  oidc {
    issuer_uri = "https://token.actions.githubusercontent.com"
  }
}

resource "google_service_account" "plan" {
  project      = var.project_id
  account_id   = "sa-terraform-plan"
  display_name = "sa-terraform-plan"
  description  = "Read-only Terraform plan identity."
}

resource "google_service_account" "apply" {
  project      = var.project_id
  account_id   = "sa-terraform-apply"
  display_name = "sa-terraform-apply"
  description  = "Protected Terraform apply identity."
}

resource "google_service_account" "ci" {
  project      = var.project_id
  account_id   = "sa-ci1"
  display_name = "sa-ci"
  description  = "Artifact Registry image push identity for backend and ai."
}

resource "google_project_iam_member" "plan_viewer" {
  project = var.project_id
  role    = "roles/viewer"
  member  = "serviceAccount:${google_service_account.plan.email}"
}

resource "google_storage_bucket_iam_member" "plan_state_read" {
  bucket = var.state_bucket_name
  role   = "roles/storage.objectViewer"
  member = "serviceAccount:${google_service_account.plan.email}"
}

resource "google_storage_bucket_iam_member" "apply_state_write" {
  bucket = var.state_bucket_name
  role   = "roles/storage.objectAdmin"
  member = "serviceAccount:${google_service_account.apply.email}"
}

resource "google_project_iam_member" "apply_roles" {
  for_each = local.apply_roles
  project  = var.project_id
  role     = each.value
  member   = "serviceAccount:${google_service_account.apply.email}"
}

resource "google_service_account_iam_member" "plan_impersonation" {
  for_each           = var.plan_repo_allowlist
  service_account_id = "projects/${var.project_id}/serviceAccounts/sa-terraform-plan@${var.project_id}.iam.gserviceaccount.com"
  role               = "roles/iam.workloadIdentityUser"
  member             = "principalSet://iam.googleapis.com/${google_iam_workload_identity_pool.main.name}/attribute.repository/Tagwuid/${each.value}"

  condition {
    title       = "terraform-plan-repo-${each.value}"
    description = "Restrict plan credentials to Tagwuid repository workflows."
    expression  = "attribute.repository_owner == 'Tagwuid' && attribute.repository == 'Tagwuid/${each.value}' && (attribute.ref.startsWith('refs/pull/') || attribute.ref == 'refs/heads/main')"
  }
}

resource "google_service_account_iam_member" "apply_impersonation" {
  service_account_id = "projects/${var.project_id}/serviceAccounts/sa-terraform-apply@${var.project_id}.iam.gserviceaccount.com"
  role               = "roles/iam.workloadIdentityUser"
  member             = "principalSet://iam.googleapis.com/${google_iam_workload_identity_pool.main.name}/attribute.repository/Tagwuid/infra"

  condition {
    title       = "terraform-apply-protected-dev-main"
    description = "Allow apply credentials only in protected dev from infra on main."
    expression  = "attribute.repository_owner == 'Tagwuid' && attribute.repository == 'Tagwuid/infra' && attribute.ref == 'refs/heads/main' && attribute.environment == 'dev'"
  }
}

resource "google_service_account_iam_member" "ci_impersonation" {
  for_each           = toset(["backend", "ai"])
  service_account_id = "projects/${var.project_id}/serviceAccounts/sa-ci1@${var.project_id}.iam.gserviceaccount.com"
  role               = "roles/iam.workloadIdentityUser"
  member             = "principalSet://iam.googleapis.com/${google_iam_workload_identity_pool.main.name}/attribute.repository/Tagwuid/${each.value}"

  condition {
    title       = "sa-ci-repository-${each.value}"
    description = "Allow image push credentials only from the backend or ai repository."
    expression  = "attribute.repository_owner == 'Tagwuid' && attribute.repository == 'Tagwuid/${each.value}'"
  }
}
