locals {
  # default jurisdiction: https://<account>.r2.cloudflarestorage.com
  # eu / fedramp:         https://<account>.<jurisdiction>.r2.cloudflarestorage.com
  endpoint_prefix = var.jurisdiction == "default" ? "" : "${var.jurisdiction}."
}

# ---------- Buckets ----------
resource "cloudflare_r2_bucket" "private" {
  account_id    = var.account_id
  name          = var.private_bucket_name
  jurisdiction  = var.jurisdiction
  location      = var.location
  storage_class = var.storage_class
}

resource "cloudflare_r2_bucket" "public" {
  account_id    = var.account_id
  name          = var.public_bucket_name
  jurisdiction  = var.jurisdiction
  location      = var.location
  storage_class = var.storage_class
}

# ---------- Lifecycle (independent per bucket) ----------
resource "cloudflare_r2_bucket_lifecycle" "private" {
  count        = var.private_lifecycle_enabled ? 1 : 0
  account_id   = var.account_id
  bucket_name  = cloudflare_r2_bucket.private.name
  jurisdiction = var.jurisdiction

  rules = [{
    id      = "delete-private-objects-after-retention"
    enabled = var.private_bucket_delete_private_objects_after_retention_enabled
    conditions = {
      prefix = ""
    }
    delete_objects_transition = {
      condition = {
        max_age = var.private_retention_days * 86400
        type    = "Age"
      }
    }
  }]
}

resource "cloudflare_r2_bucket_lifecycle" "public" {
  count        = var.public_lifecycle_enabled ? 1 : 0
  account_id   = var.account_id
  bucket_name  = cloudflare_r2_bucket.public.name
  jurisdiction = var.jurisdiction

  rules = [{
    id      = "delete-public-objects-after-retention"
    enabled = var.public_bucket_delete_public_objects_after_retention_enabled
    conditions = {
      prefix = ""
    }
    delete_objects_transition = {
      condition = {
        max_age = var.public_retention_days * 86400
        type    = "Age"
      }
    }
  }]
}
