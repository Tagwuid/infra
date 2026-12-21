# GitHub -> GCP Workload Identity Federation (Z5). Applied once from a laptop;
# see docs/operations/bootstrap.md. No JSON keys are ever created.
#
# Who can get which identity:
#   sa-terraform-plan   any workflow run of Tagwuid/infra (PRs and main); read-only roles.
#   sa-terraform-apply  only Tagwuid/infra, ref refs/heads/main, GitHub Environment dev.
#   sa-ci               Tagwuid/backend and Tagwuid/ai; created and bound in the
#                       service-accounts module (Z7) using the pool_name output.
#
# IAM Conditions cannot read token attributes, so every restriction lives in the
# provider: attribute_condition filters tokens, and attribute_mapping computes the
# attributes that the principalSet bindings below match exactly.

locals {
  repositories       = [for r in var.allowed_repositories : "${var.github_org}/${r}"]
  terraform_repo     = "${var.github_org}/${var.terraform_repository}"
  repository_literal = join(", ", [for r in local.repositories : "'${r}'"])

  # 'allowed' only for the apply job: repo infra, ref main, environment dev.
  # sub and ref are present in every GitHub token; the environment is read from
  # sub (":environment:<name>" suffix) so no optional claim is referenced.
  terraform_apply_expression = join(" && ", [
    "assertion.repository == '${local.terraform_repo}'",
    "assertion.ref == 'refs/heads/main'",
    "assertion.sub.endsWith(':environment:${var.apply_environment}')",
  ])

  plan_roles = concat(
    var.base_plan_roles,
    var.enable_pending_module_roles ? var.pending_plan_roles : [],
    var.enable_monitoring_roles ? ["roles/monitoring.viewer"] : [],
  )
  apply_roles = concat(
    var.base_apply_roles,
    var.enable_pending_module_roles ? var.pending_apply_roles : [],
    var.enable_monitoring_roles ? ["roles/monitoring.editor"] : [],
  )
}

resource "google_iam_workload_identity_pool" "github" {
  project                   = var.project_id
  workload_identity_pool_id = var.pool_id
  display_name              = "GitHub Actions"
  description               = "OIDC federation for ${var.github_org} GitHub workflows."
}

resource "google_iam_workload_identity_pool_provider" "github" {
  project                            = var.project_id
  workload_identity_pool_id          = google_iam_workload_identity_pool.github.workload_identity_pool_id
  workload_identity_pool_provider_id = var.provider_id
  display_name                       = "GitHub"
  description                        = "GitHub Actions OIDC tokens for ${join(", ", local.repositories)}."

  attribute_mapping = {
    "google.subject"                = "assertion.sub"
    "attribute.repository"          = "assertion.repository"
    "attribute.repository_owner"    = "assertion.repository_owner"
    "attribute.repository_owner_id" = "assertion.repository_owner_id"
    "attribute.ref"                 = "assertion.ref"
    "attribute.terraform_apply"     = "(${local.terraform_apply_expression}) ? 'allowed' : 'denied'"
  }

  # Reject every token that is not from the Tagwuid organization (name and
  # immutable numeric ID) and from one of the allowed repositories.
  attribute_condition = join(" && ", [
    "assertion.repository_owner == '${var.github_org}'",
    "assertion.repository_owner_id == '${var.github_org_id}'",
    "assertion.repository in [${local.repository_literal}]",
  ])

  oidc {
    issuer_uri = "https://token.actions.githubusercontent.com"
  }
}

resource "google_service_account" "terraform_plan" {
  project      = var.project_id
  account_id   = "sa-terraform-plan"
  display_name = "sa-terraform-plan"
  description  = "Read-only Terraform plan identity for ${local.terraform_repo} workflows."
}

resource "google_service_account" "terraform_apply" {
  project      = var.project_id
  account_id   = "sa-terraform-apply"
  display_name = "sa-terraform-apply"
  description  = "Terraform apply identity: ${local.terraform_repo}, main, Environment ${var.apply_environment} only."
}

# ---- who may impersonate which identity ----

resource "google_service_account_iam_member" "terraform_plan_wif" {
  service_account_id = google_service_account.terraform_plan.name
  role               = "roles/iam.workloadIdentityUser"
  member             = "principalSet://iam.googleapis.com/${google_iam_workload_identity_pool.github.name}/attribute.repository/${local.terraform_repo}"
}

resource "google_service_account_iam_member" "terraform_apply_wif" {
  service_account_id = google_service_account.terraform_apply.name
  role               = "roles/iam.workloadIdentityUser"
  member             = "principalSet://iam.googleapis.com/${google_iam_workload_identity_pool.github.name}/attribute.terraform_apply/allowed"
}

# ---- state bucket access ----

resource "google_storage_bucket_iam_member" "terraform_plan_state_read" {
  bucket = local.state_bucket_name
  role   = "roles/storage.objectViewer"
  member = google_service_account.terraform_plan.member
}

resource "google_storage_bucket_iam_member" "terraform_apply_state_write" {
  bucket = local.state_bucket_name
  role   = "roles/storage.objectAdmin"
  member = google_service_account.terraform_apply.member
}

# ---- project roles ----

# Refreshing a Redis instance with AUTH reads its AUTH string, which
# roles/redis.viewer excludes. This role adds that single permission.
resource "google_project_iam_custom_role" "terraform_plan_redis_auth" {
  project     = var.project_id
  role_id     = "terraformPlanRedisAuth"
  title       = "Terraform plan: read Redis AUTH string"
  permissions = ["redis.instances.getAuthString"]
}

resource "google_project_iam_member" "terraform_plan_redis_auth" {
  project = var.project_id
  role    = google_project_iam_custom_role.terraform_plan_redis_auth.name
  member  = google_service_account.terraform_plan.member
}

resource "google_project_iam_member" "terraform_plan" {
  for_each = toset(local.plan_roles)

  project = var.project_id
  role    = each.value
  member  = google_service_account.terraform_plan.member
}

resource "google_project_iam_member" "terraform_apply" {
  for_each = toset(local.apply_roles)

  project = var.project_id
  role    = each.value
  member  = google_service_account.terraform_apply.member
}

# The apply identity manages project-level grants for runtime service accounts
# (Z7), so it needs setIamPolicy on the project. The condition limits it to
# adding or removing exactly the listed roles; it cannot grant itself owner.
resource "google_project_iam_member" "terraform_apply_project_iam" {
  project = var.project_id
  role    = "roles/resourcemanager.projectIamAdmin"
  member  = google_service_account.terraform_apply.member

  condition {
    title       = "only-runtime-roles"
    description = "May only grant or revoke the roles the service-accounts module manages."
    expression  = "api.getAttribute('iam.googleapis.com/modifiedGrantsByRole', []).hasOnly([${join(", ", [for r in var.grantable_project_roles : "'${r}'"])}])"
  }
}

locals {
  state_bucket_name = coalesce(var.state_bucket_name, "${var.project_id}-tfstate")
}
