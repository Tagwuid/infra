# Terraform state bucket (Z2). Applied once from a laptop; see docs/operations/bootstrap.md.
locals {
  bucket_name = coalesce(var.bucket_name, "${var.project_id}-tfstate")
}

resource "google_storage_bucket" "terraform_state" {
  project  = var.project_id
  name     = local.bucket_name
  location = var.region

  storage_class               = "STANDARD"
  uniform_bucket_level_access = true
  public_access_prevention    = "enforced"
  force_destroy               = false

  labels = {
    app        = "tagwuid"
    env        = var.env
    component  = "terraform-state"
    managed_by = "terraform"
  }

  versioning {
    enabled = true
  }

  # Keep old state versions long enough to recover from a bad apply, then delete them.
  lifecycle_rule {
    action {
      type = "Delete"
    }

    condition {
      age            = 7
      matches_prefix = ["tfplans/"]
      with_state     = "LIVE"
    }
  }

  # Saved plans are sensitive and should not outlive their manual apply window.
  lifecycle_rule {
    action {
      type = "Delete"
    }

    condition {
      days_since_noncurrent_time = 1
      matches_prefix             = ["tfplans/"]
      with_state                 = "ARCHIVED"
    }
  }

  lifecycle_rule {
    action {
      type = "Delete"
    }

    condition {
      with_state                 = "ARCHIVED"
      days_since_noncurrent_time = var.noncurrent_version_days
    }
  }

  # Never keep more than this many old versions of one state file.
  lifecycle_rule {
    action {
      type = "Delete"
    }

    condition {
      with_state         = "ARCHIVED"
      num_newer_versions = var.max_noncurrent_versions
    }
  }

  lifecycle {
    prevent_destroy = true
  }
}
