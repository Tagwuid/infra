output "bucket_name" {
  description = "Name of the Terraform state bucket. Set it as the GitHub variable TF_STATE_BUCKET and pass it to -backend-config."
  value       = google_storage_bucket.terraform_state.name
}

output "bucket_url" {
  description = "gs:// URL of the Terraform state bucket."
  value       = google_storage_bucket.terraform_state.url
}
