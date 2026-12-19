resource "google_artifact_registry_repository" "containers" {
  project       = var.project_id
  location      = var.region
  repository_id = "containers"
  description   = "Container images for Tagwuid backend, ai, and live services."
  format        = "DOCKER"

  labels = {
    app        = "tagwuid"
    env        = "dev"
    component  = "artifact-registry"
    managed_by = "terraform"
  }

  cleanup_policy_dry_run = false

  cleanup_policies {
    id     = "delete-untagged"
    action = "DELETE"

    condition {
      tag_state  = "UNTAGGED"
      older_than = "7d"
    }
  }

  cleanup_policies {
    id     = "keep-last-tagged"
    action = "KEEP"

    most_recent_versions {
      keep_count = var.keep_tagged_versions
    }
  }

  docker_config {
    immutable_tags = true
  }
}

resource "google_artifact_registry_repository_iam_member" "ci_writer" {
  project    = var.project_id
  location   = var.region
  repository = google_artifact_registry_repository.containers.repository_id
  role       = "roles/artifactregistry.writer"
  member     = "serviceAccount:${var.ci_service_account_email}"
}
