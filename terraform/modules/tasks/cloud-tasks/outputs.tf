output "queue_id" {
  description = "Fully qualified Cloud Tasks queue resource ID."
  value       = google_cloud_tasks_queue.this.id
}

output "queue_name" {
  description = "Cloud Tasks queue name."
  value       = google_cloud_tasks_queue.this.name
}

output "dispatch_deadline_seconds" {
  description = "Validated HTTP task deadline; the backend must set it on each task."
  value       = var.dispatch_deadline_seconds
}
