output "id" {
  description = "Fully qualified service ID."
  value       = google_cloud_run_v2_service.this.id
}

output "name" {
  description = "Service name."
  value       = google_cloud_run_v2_service.this.name
}

output "location" {
  description = "Service region."
  value       = google_cloud_run_v2_service.this.location
}

output "uri" {
  description = "Service URL (https://...run.app). Also the OIDC/ID-token audience for authenticated callers."
  value       = google_cloud_run_v2_service.this.uri
}

output "latest_ready_revision" {
  description = "Name of the latest ready revision."
  value       = google_cloud_run_v2_service.this.latest_ready_revision
}

output "service_account_email" {
  description = "Runtime service account."
  value       = var.service_account_email
}
