output "pool_name" {
  description = "Full WIF pool resource name."
  value       = google_iam_workload_identity_pool.main.name
}

output "provider_name" {
  description = "Full GitHub OIDC provider resource name."
  value       = google_iam_workload_identity_pool_provider.github.name
}

output "plan_service_account_email" {
  description = "Read-only plan service account email."
  value       = google_service_account.plan.email
}

output "apply_service_account_email" {
  description = "Protected apply service account email."
  value       = google_service_account.apply.email
}

output "ci_service_account_email" {
  description = "Artifact push service account email."
  value       = google_service_account.ci.email
}
