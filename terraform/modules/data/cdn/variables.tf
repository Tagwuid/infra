variable "account_id" {
  description = "Cloudflare account ID that owns the R2 bucket."
  type        = string
}

variable "zone_id" {
  description = "Cloudflare zone ID of the domain (the zone must be in the same account)."
  type        = string
}

variable "public_bucket_name" {
  description = "R2 bucket to expose through the CDN domain. Pass module.r2.public_bucket_name."
  type        = string
}

variable "public_domain" {
  description = "Custom domain serving the public R2 bucket, e.g. cdn.example.com."
  type        = string
}

variable "enabled" {
  description = "Whether public CDN delivery is enabled."
  type        = bool
  default     = true
}

variable "minimum_tls" {
  description = "Minimum TLS version accepted by the custom domain."
  type        = string
  default     = "1.2"

  validation {
    condition     = contains(["1.0", "1.1", "1.2", "1.3"], var.minimum_tls)
    error_message = "minimum_tls must be 1.0, 1.1, 1.2, or 1.3."
  }
}