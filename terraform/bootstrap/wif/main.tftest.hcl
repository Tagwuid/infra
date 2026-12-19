mock_provider "google" {}

run "wif_conditions" {
  variables {
    project_id = "tagwuid-dev"
  }

  assert {
    condition     = google_iam_workload_identity_pool_provider.github.attribute_condition == "assertion.repository_owner == 'Tagwuid'"
    error_message = "The WIF provider must require the Tagwuid organization."
  }

  assert {
    condition     = strcontains(google_service_account_iam_member.apply_impersonation.condition[0].expression, "attribute.environment == 'dev'")
    error_message = "Apply credentials must require environment dev."
  }

  assert {
    condition     = strcontains(google_service_account_iam_member.apply_impersonation.condition[0].expression, "attribute.ref == 'refs/heads/main'")
    error_message = "Apply credentials must require main."
  }

  assert {
    condition     = google_project_iam_member.plan_viewer.role == "roles/viewer"
    error_message = "The plan identity must use a read-only viewer role."
  }

  assert {
    condition     = google_storage_bucket_iam_member.plan_state_read.role == "roles/storage.objectViewer"
    error_message = "The plan identity must only read state objects."
  }
}
