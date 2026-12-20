# Secret Manager containers and who may read them (Z8).
# Values are NEVER managed here: they are added out of band
# (gcloud secrets versions add NAME --data-file=-), except REDIS_AUTH, whose
# version is written by the redis module (A3).

locals {
  labels = {
    app        = "tagwuid"
    env        = var.env
    component  = "secrets"
    managed_by = "terraform"
  }

  # "<SECRET>/<accessor>" => binding. Keys come from variables only, so they
  # are known at plan time even when the emails are not.
  accessor_bindings = merge([
    for name, cfg in var.secrets : {
      for accessor in cfg.accessors : "${name}/${accessor}" => {
        secret = name
        member = "serviceAccount:${var.accessor_emails[accessor]}"
      }
    }
  ]...)
}

resource "google_secret_manager_secret" "this" {
  for_each = var.secrets

  project   = var.project_id
  secret_id = each.key
  labels    = local.labels

  annotations = {
    description = each.value.description
  }

  replication {
    user_managed {
      dynamic "replicas" {
        for_each = var.replica_locations
        content {
          location = replicas.value
        }
      }
    }
  }

  # Deleting a secret deletes every value added by hand.
  lifecycle {
    prevent_destroy = true
  }
}

resource "google_secret_manager_secret_iam_member" "accessor" {
  for_each = local.accessor_bindings

  project   = var.project_id
  secret_id = google_secret_manager_secret.this[each.value.secret].secret_id
  role      = "roles/secretmanager.secretAccessor"
  member    = each.value.member
}
