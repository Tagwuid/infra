output "api_email" {
  description = "Email address of the API service account."
  value       = google_service_account.api.email
}

output "worker_email" {
  description = "Email address of the Worker service account."
  value       = google_service_account.worker.email
}

output "ml_email" {
  description = "Email address of the ML service account."
  value       = google_service_account.ml.email
}

output "live_email" {
  description = "Email address of the live service account."
  value       = google_service_account.live.email
}

output "task_invoker_email" {
  description = "Email address of the Cloud Tasks invoker service account."
  value       = google_service_account.task_invoker.email
}

output "ci_email" {
  description = "Email address of the sa-ci image-push service account."
  value       = google_service_account.ci.email
}

output "service_account_emails" {
  description = "Map of all service-account identities for module consumers."
  value = {
    api          = google_service_account.api.email
    worker       = google_service_account.worker.email
    ml           = google_service_account.ml.email
    live         = google_service_account.live.email
    task_invoker = google_service_account.task_invoker.email
    ci           = google_service_account.ci.email
  }
}
