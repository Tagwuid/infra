mock_provider "google" {}

run "creates_queue_with_scoped_enqueuer_access" {
  command = plan

  variables {
    project_id                = "example-project"
    location                  = "europe-west1"
    queue_name                = "tajweed-analysis"
    api_service_account_email = "sa-api@example-project.iam.gserviceaccount.com"
    worker_timeout_seconds    = 540
    dispatch_deadline_seconds = 600

    retry_config = {
      max_attempts               = 5
      max_retry_duration_seconds = 3600
      min_backoff_seconds        = 10
      max_backoff_seconds        = 300
      max_doublings              = 5
    }

    rate_limits = {
      max_dispatches_per_second = 5
      max_concurrent_dispatches = 5
    }
  }

  assert {
    condition     = google_cloud_tasks_queue.this.project == "example-project" && google_cloud_tasks_queue.this.location == "europe-west1"
    error_message = "The queue must use the configured project and location."
  }

  assert {
    condition     = google_cloud_tasks_queue_iam_member.api_enqueuer.role == "roles/cloudtasks.enqueuer" && google_cloud_tasks_queue_iam_member.api_enqueuer.member == "serviceAccount:sa-api@example-project.iam.gserviceaccount.com"
    error_message = "Only the API service account should receive the queue enqueuer role."
  }

  assert {
    condition     = google_cloud_tasks_queue.this.retry_config[0].max_attempts == 5 && google_cloud_tasks_queue.this.rate_limits[0].max_concurrent_dispatches == 5 && google_cloud_tasks_queue.this.rate_limits[0].max_dispatches_per_second == 5
    error_message = "The queue must use the configured retry and dispatch limits."
  }

  assert {
    condition     = output.dispatch_deadline_seconds == 600
    error_message = "The validated task dispatch deadline must be exported to the backend."
  }
}

run "rejects_deadline_not_longer_than_worker_timeout" {
  command = plan

  variables {
    project_id                = "example-project"
    location                  = "europe-west1"
    queue_name                = "tajweed-analysis"
    api_service_account_email = "sa-api@example-project.iam.gserviceaccount.com"
    worker_timeout_seconds    = 600
    dispatch_deadline_seconds = 600

    retry_config = {
      max_attempts               = 5
      max_retry_duration_seconds = 3600
      min_backoff_seconds        = 10
      max_backoff_seconds        = 300
      max_doublings              = 5
    }

    rate_limits = {
      max_dispatches_per_second = 5
      max_concurrent_dispatches = 5
    }
  }

  expect_failures = [google_cloud_tasks_queue.this]
}
