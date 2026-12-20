output "api_email" {
  description = "Email of sa-api."
  value       = google_service_account.this["api"].email
}

output "worker_email" {
  description = "Email of sa-worker."
  value       = google_service_account.this["worker"].email
}

output "ml_email" {
  description = "Email of the ml service account (account ID sa-ml1)."
  value       = google_service_account.this["ml"].email
}

output "live_email" {
  description = "Email of sa-live."
  value       = google_service_account.this["live"].email
}

output "task_invoker_email" {
  description = "Email of sa-task-invoker (OIDC identity of Cloud Tasks; api needs it as an env var)."
  value       = google_service_account.this["task_invoker"].email
}

output "ci_email" {
  description = "Email of the CI image-push account (account ID sa-ci1)."
  value       = google_service_account.this["ci"].email
}

output "service_account_emails" {
  description = "Map of logical name (api, worker, ml, live, task_invoker, ci) to email."
  value       = { for k, sa in google_service_account.this : k => sa.email }
}

output "service_account_members" {
  description = "Map of logical name to IAM member string (serviceAccount:<email>)."
  value       = { for k, sa in google_service_account.this : k => sa.member }
}
