resource "cloudflare_r2_custom_domain" "public" {
  account_id  = var.account_id
  bucket_name = var.public_bucket_name
  domain      = var.public_domain
  zone_id     = var.zone_id
  enabled     = var.enabled
  min_tls     = var.minimum_tls
}