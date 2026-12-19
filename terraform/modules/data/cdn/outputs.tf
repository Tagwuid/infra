output "public_url" {
  description = "HTTPS URL for public CDN delivery."
  value       = "https://${var.public_domain}"
}

output "ownership_status" {
  description = "Cloudflare custom-domain ownership status."
  value       = try(cloudflare_r2_custom_domain.public.status.ownership, null)
}

output "ssl_status" {
  description = "Cloudflare custom-domain SSL status."
  value       = try(cloudflare_r2_custom_domain.public.status.ssl, null)
}