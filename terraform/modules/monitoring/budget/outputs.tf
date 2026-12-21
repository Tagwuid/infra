output "id" {
  description = "Fully qualified Cloud Billing budget resource ID."
  value       = google_billing_budget.this.id
}

output "name" {
  description = "Cloud Billing budget resource name."
  value       = google_billing_budget.this.name
}
