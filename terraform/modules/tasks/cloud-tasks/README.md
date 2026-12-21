# Cloud Tasks queue

Creates a Cloud Tasks queue with configurable retry and dispatch-rate limits, and grants the
provided API service account `roles/cloudtasks.enqueuer` on that queue only. It does not depend
on the compute module or require a Worker URL.

Cloud Tasks stores `dispatch_deadline` on each task, not on the queue. This module validates
that the supplied HTTP task deadline is greater than the Worker timeout and exports it as
`dispatch_deadline_seconds`; the backend must use that output when constructing every task.
HTTP task deadlines must be between 15 and 1800 seconds.

## Usage

```hcl
module "cloud_tasks" {
  source = "../../modules/tasks/cloud-tasks"

  project_id                = var.project_id
  location                  = var.region
  queue_name                = "tajweed-analysis"
  api_service_account_email = module.service_accounts.api_email

  worker_timeout_seconds   = 540
  dispatch_deadline_seconds = 600

  retry_config = {
    max_attempts                 = 5
    max_retry_duration_seconds   = 3600
    min_backoff_seconds          = 10
    max_backoff_seconds          = 300
    max_doublings                = 5
  }

  rate_limits = {
    max_dispatches_per_second = 5
    max_concurrent_dispatches = 5
  }
}
```

The numeric retry, concurrency, and timeout values above are illustrative. Choose them with the
backend team; the dispatch deadline must remain longer than the confirmed Worker timeout.
