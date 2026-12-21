resource "google_cloud_tasks_queue" "this" {
  project  = var.project_id
  location = var.location
  name     = var.queue_name

  retry_config {
    max_attempts       = var.retry_config.max_attempts
    max_retry_duration = "${var.retry_config.max_retry_duration_seconds}s"
    min_backoff        = "${var.retry_config.min_backoff_seconds}s"
    max_backoff        = "${var.retry_config.max_backoff_seconds}s"
    max_doublings      = var.retry_config.max_doublings
  }

  rate_limits {
    max_dispatches_per_second = var.rate_limits.max_dispatches_per_second
    max_concurrent_dispatches = var.rate_limits.max_concurrent_dispatches
  }

  lifecycle {
    precondition {
      condition     = var.dispatch_deadline_seconds > var.worker_timeout_seconds
      error_message = "dispatch_deadline_seconds must be longer than worker_timeout_seconds."
    }
  }
}

resource "google_cloud_tasks_queue_iam_member" "api_enqueuer" {
  project  = google_cloud_tasks_queue.this.project
  location = google_cloud_tasks_queue.this.location
  name     = google_cloud_tasks_queue.this.name
  role     = "roles/cloudtasks.enqueuer"
  member   = "serviceAccount:${var.api_service_account_email}"
}
