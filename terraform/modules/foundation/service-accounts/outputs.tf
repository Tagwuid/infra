output "api_email" {
  description = "Email address of the API service account."
  value       = google_service_account.api.email
}

output "worker_email" {
  description = "Email address of the Worker service account."
  value       = google_service_account.worker.email
}
