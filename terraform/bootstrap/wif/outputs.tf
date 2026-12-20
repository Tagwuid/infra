output "provider_name" {
  description = "Full provider resource name. Set it as the GitHub variable WIF_PROVIDER."
  value       = google_iam_workload_identity_pool_provider.github.name
}

output "pool_name" {
  description = "Full pool resource name (projects/NUMBER/locations/global/workloadIdentityPools/ID). Input github_wif_pool_name of environments/dev, used by the service-accounts module to bind sa-ci."
  value       = google_iam_workload_identity_pool.github.name
}

output "plan_service_account_email" {
  description = "Set it as the GitHub variable TF_PLAN_SA."
  value       = google_service_account.terraform_plan.email
}

output "apply_service_account_email" {
  description = "Set it as the GitHub variable TF_APPLY_SA."
  value       = google_service_account.terraform_apply.email
}
