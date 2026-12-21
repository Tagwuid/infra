variable "project_id" {
  description = "Google Cloud project that owns the queue."
  type        = string
}

variable "location" {
  description = "Region where the Cloud Tasks queue is created."
  type        = string
}

variable "queue_name" {
  description = "Cloud Tasks queue name."
  type        = string

  validation {
    condition     = length(trimspace(var.queue_name)) > 0 && length(var.queue_name) <= 100
    error_message = "queue_name must be non-empty and no longer than 100 characters."
  }
}

variable "api_service_account_email" {
  description = "Service account email granted permission to enqueue tasks."
  type        = string

  validation {
    condition     = can(regex("^[^@\\s]+@[^@\\s]+\\.iam\\.gserviceaccount\\.com$", var.api_service_account_email))
    error_message = "api_service_account_email must be a Google Cloud service account email."
  }
}

variable "worker_timeout_seconds" {
  description = "Worker HTTP request timeout in seconds."
  type        = number

  validation {
    condition     = var.worker_timeout_seconds > 0 && floor(var.worker_timeout_seconds) == var.worker_timeout_seconds
    error_message = "worker_timeout_seconds must be a positive whole number."
  }
}

variable "dispatch_deadline_seconds" {
  description = "HTTP task dispatch deadline in seconds; the backend must apply this to each task."
  type        = number

  validation {
    condition = (
      var.dispatch_deadline_seconds >= 15 &&
      var.dispatch_deadline_seconds <= 1800 &&
      floor(var.dispatch_deadline_seconds) == var.dispatch_deadline_seconds
    )
    error_message = "HTTP task dispatch_deadline_seconds must be a whole number between 15 and 1800 seconds."
  }
}

variable "retry_config" {
  description = "Cloud Tasks retry policy."
  type = object({
    max_attempts               = number
    max_retry_duration_seconds = number
    min_backoff_seconds        = number
    max_backoff_seconds        = number
    max_doublings              = number
  })

  validation {
    condition = (
      var.retry_config.max_attempts >= 1 &&
      floor(var.retry_config.max_attempts) == var.retry_config.max_attempts &&
      var.retry_config.max_retry_duration_seconds > 0 &&
      floor(var.retry_config.max_retry_duration_seconds) == var.retry_config.max_retry_duration_seconds &&
      var.retry_config.min_backoff_seconds > 0 &&
      floor(var.retry_config.min_backoff_seconds) == var.retry_config.min_backoff_seconds &&
      var.retry_config.max_backoff_seconds >= var.retry_config.min_backoff_seconds &&
      floor(var.retry_config.max_backoff_seconds) == var.retry_config.max_backoff_seconds &&
      var.retry_config.max_doublings >= 0 &&
      floor(var.retry_config.max_doublings) == var.retry_config.max_doublings
    )
    error_message = "retry_config values must be valid positive whole-second durations and retry counts."
  }
}

variable "rate_limits" {
  description = "Cloud Tasks queue dispatch rate and concurrency limits."
  type = object({
    max_dispatches_per_second = number
    max_concurrent_dispatches = number
  })

  validation {
    condition = (
      var.rate_limits.max_dispatches_per_second > 0 &&
      var.rate_limits.max_concurrent_dispatches > 0 &&
      floor(var.rate_limits.max_concurrent_dispatches) == var.rate_limits.max_concurrent_dispatches
    )
    error_message = "rate_limits must use positive dispatch rates and a positive whole-number concurrency limit."
  }
}
