mock_provider "google" {}

run "registry_policy" {
  variables {
    project_id               = "tagwuid-dev"
    ci_service_account_email = "sa-ci1@tagwuid-dev.iam.gserviceaccount.com"
  }

  assert {
    condition     = google_artifact_registry_repository.containers.repository_id == "containers"
    error_message = "The repository must be named containers."
  }

  assert {
    condition     = google_artifact_registry_repository.containers.location == "europe-west1"
    error_message = "The repository must use europe-west1."
  }

  assert {
    condition     = google_artifact_registry_repository.containers.format == "DOCKER"
    error_message = "The repository must store Docker images."
  }

  assert {
    condition     = google_artifact_registry_repository_iam_member.ci_writer.role == "roles/artifactregistry.writer"
    error_message = "Only Artifact Registry writer access must be granted to sa-ci."
  }

  assert {
    condition     = google_artifact_registry_repository.containers.docker_config[0].immutable_tags == true
    error_message = "Docker tags must be immutable."
  }
}
