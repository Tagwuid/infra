# One Docker repository for every image (Z9, rule 6.2): repo "containers",
# images backend (api + worker), ai (ml) and live. Tags are immutable commit SHAs.
resource "google_artifact_registry_repository" "containers" {
  project       = var.project_id
  location      = var.region
  repository_id = "containers"
  description   = "Tagwuid images: backend (api, worker), ai (ml), live. Tag = short commit SHA."
  format        = "DOCKER"

  labels = {
    app        = "tagwuid"
    env        = var.env
    component  = "artifact-registry"
    managed_by = "terraform"
  }

  # A tag can never be moved to another image, so a deployed SHA always means the same bytes.
  docker_config {
    immutable_tags = true
  }

  cleanup_policy_dry_run = false

  cleanup_policies {
    id     = "delete-untagged"
    action = "DELETE"

    condition {
      tag_state  = "UNTAGGED"
      older_than = "604800s"
    }
  }

  cleanup_policies {
    id     = "keep-recent-tagged"
    action = "KEEP"

    most_recent_versions {
      keep_count = var.keep_tagged_versions
    }
  }
}

resource "google_artifact_registry_repository_iam_member" "ci_writer" {
  project    = google_artifact_registry_repository.containers.project
  location   = google_artifact_registry_repository.containers.location
  repository = google_artifact_registry_repository.containers.name
  role       = "roles/artifactregistry.writer"
  member     = "serviceAccount:${var.ci_service_account_email}"
}
