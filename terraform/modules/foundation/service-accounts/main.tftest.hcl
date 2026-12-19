mock_provider "google" {}

run "least_privilege_account_matrix" {
  variables {
    project_id = "tagwuid-dev"
  }

  assert {
    condition     = google_service_account.api.account_id == "sa-api"
    error_message = "sa-api account ID must be sa-api."
  }

  assert {
    condition     = google_service_account.worker.account_id == "sa-worker"
    error_message = "sa-worker account ID must be sa-worker."
  }

  assert {
    condition     = google_service_account.ml.account_id == "sa-ml1" && google_service_account.ml.display_name == "sa-ml"
    error_message = "The logical sa-ml identity requires sa-ml1 as the GCP account ID."
  }

  assert {
    condition     = google_service_account.live.account_id == "sa-live"
    error_message = "sa-live account ID must be sa-live."
  }

  assert {
    condition     = google_service_account.task_invoker.account_id == "sa-task-invoker"
    error_message = "sa-task-invoker account ID must be sa-task-invoker."
  }

  assert {
    condition     = google_service_account.ci.account_id == "sa-ci1" && google_service_account.ci.display_name == "sa-ci"
    error_message = "The logical sa-ci identity requires sa-ci1 as the GCP account ID."
  }

  assert {
    condition     = google_project_iam_member.api_cloudtasks_enqueuer.role == "roles/cloudtasks.enqueuer"
    error_message = "Only the Cloud Tasks enqueuer role may be granted to sa-api here."
  }

  assert {
    condition     = google_service_account_iam_member.api_task_invoker_user.role == "roles/iam.serviceAccountUser"
    error_message = "sa-api must receive serviceAccountUser on sa-task-invoker."
  }
}
