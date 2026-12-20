mock_provider "google" {
  mock_resource "google_service_account" {
    defaults = {
      name   = "projects/tagwuid-dev/serviceAccounts/x@tagwuid-dev.iam.gserviceaccount.com"
      member = "serviceAccount:x@tagwuid-dev.iam.gserviceaccount.com"
    }
  }
}

variables {
  project_id           = "tagwuid-dev"
  github_wif_pool_name = "projects/123456789/locations/global/workloadIdentityPools/tagwuid-github"
}

run "account_matrix" {
  command = plan

  assert {
    condition     = toset(keys(google_service_account.this)) == toset(["api", "worker", "ml", "live", "task_invoker", "ci"])
    error_message = "The six plan identities must exist."
  }

  assert {
    condition     = alltrue([for sa in google_service_account.this : can(regex("^[a-z][a-z0-9-]{4,28}[a-z0-9]$", sa.account_id))])
    error_message = "Every account ID must be 6-30 characters, lowercase, digits and hyphens."
  }

  assert {
    condition     = alltrue([for k, sa in google_service_account.this : startswith(sa.account_id, "sa-")])
    error_message = "Account IDs follow sa-<name> (rule 6.2)."
  }

  assert {
    condition     = google_service_account.this["ml"].account_id == "sa-ml1" && google_service_account.this["ci"].account_id == "sa-ci1"
    error_message = "sa-ml and sa-ci are 5 characters; the recorded IDs are sa-ml1 and sa-ci1."
  }
}

run "least_privilege" {
  command = plan

  assert {
    condition     = alltrue([for b in google_project_iam_member.this : !contains(["roles/owner", "roles/editor", "roles/viewer"], b.role)])
    error_message = "No primitive roles."
  }

  assert {
    condition     = length([for k, v in google_project_iam_member.this : k if startswith(k, "ml/") || startswith(k, "live/") || startswith(k, "task_invoker/") || startswith(k, "ci/")]) == 0
    error_message = "ml, live, task_invoker and ci must have no project roles."
  }

  assert {
    condition     = toset([for b in google_project_iam_member.this : b.role]) == toset(["roles/cloudsql.client", "roles/cloudtasks.enqueuer"])
    error_message = "Only cloudsql.client and cloudtasks.enqueuer may be granted at project level."
  }

  assert {
    condition     = google_project_iam_member.this["api/cloudtasks_enqueuer"].role == "roles/cloudtasks.enqueuer"
    error_message = "api must be able to enqueue tasks."
  }

  assert {
    condition     = google_service_account_iam_member.api_acts_as_task_invoker.role == "roles/iam.serviceAccountUser"
    error_message = "api must be able to act as sa-task-invoker."
  }
}

run "ci_binding_uses_backend_and_ai_only" {
  command = apply

  assert {
    condition     = toset(keys(google_service_account_iam_member.ci_wif)) == toset(["backend", "ai"])
    error_message = "Only backend and ai may impersonate sa-ci."
  }

  assert {
    condition     = google_service_account_iam_member.ci_wif["ai"].member == "principalSet://iam.googleapis.com/projects/123456789/locations/global/workloadIdentityPools/tagwuid-github/attribute.repository/Tagwuid/ai"
    error_message = "sa-ci binding must target the repository principal set."
  }
}

run "enqueuer_can_move_to_the_queue" {
  command = plan

  variables {
    grant_project_level_enqueuer = false
  }

  assert {
    condition     = !contains(keys(google_project_iam_member.this), "api/cloudtasks_enqueuer")
    error_message = "The project-level enqueuer grant must be removable once A5 grants it on the queue."
  }
}

run "no_pool_no_ci_binding" {
  command = plan

  variables {
    github_wif_pool_name = null
  }

  assert {
    condition     = length(google_service_account_iam_member.ci_wif) == 0
    error_message = "Without a pool there is no sa-ci binding."
  }
}

run "unknown_ci_repository_is_rejected" {
  command = plan

  variables {
    ci_repositories = ["backend", "live"]
  }

  expect_failures = [var.ci_repositories]
}
