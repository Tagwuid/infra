output "bucket_name" {
  description = "Name of the GCS Terraform state bucket."
  value       = google_storage_bucket.terraform_state.name
}

output "bucket_url" {
  description = "gs:// URL of the Terraform state bucket."
  value       = google_storage_bucket.terraform_state.url
}
