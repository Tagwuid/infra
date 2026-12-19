output "private_bucket_name" {
  description = "Name of the private bucket."
  value       = cloudflare_r2_bucket.private.name
}

output "public_bucket_name" {
  description = "Name of the public bucket."
  value       = cloudflare_r2_bucket.public.name
}

output "endpoint" {
  description = "S3-compatible endpoint for R2 (depends on the jurisdiction)."
  value       = "https://${var.account_id}.${local.endpoint_prefix}r2.cloudflarestorage.com"
}