mock_provider "google" {}

variables {
  project_id               = "tagwuid-dev"
  ci_service_account_email = "sa-ci1@tagwuid-dev.iam.gserviceaccount.com"
}

run "registry_policy" {
  command = apply

  assert {
    condition     = google_artifact_registry_repository.containers.repository_id == "containers" && google_artifact_registry_repository.containers.format == "DOCKER"
    error_message = "One Docker repository named containers (rule 6.2)."
  }

  assert {
    condition     = google_artifact_registry_repository.containers.location == "europe-west1"
    error_message = "The repository must be in europe-west1 (D1)."
  }

  assert {
    condition     = google_artifact_registry_repository.containers.docker_config[0].immutable_tags == true
    error_message = "Tags must be immutable."
  }

  assert {
    condition     = google_artifact_registry_repository_iam_member.ci_writer.role == "roles/artifactregistry.writer" && google_artifact_registry_repository_iam_member.ci_writer.member == "serviceAccount:sa-ci1@tagwuid-dev.iam.gserviceaccount.com"
    error_message = "sa-ci gets writer on this repository only."
  }

  assert {
    condition     = alltrue([for k in ["app", "env", "component", "managed_by"] : contains(keys(google_artifact_registry_repository.containers.labels), k)])
    error_message = "Labels app, env, component and managed_by are required."
  }

  assert {
    condition     = toset(keys(output.image_repositories)) == toset(["backend", "ai", "live"])
    error_message = "Images backend, ai and live (rule 6.2)."
  }
}

run "not_an_email_is_rejected" {
  command = plan
  variables {
    ci_service_account_email = "sa-ci"
  }
  expect_failures = [var.ci_service_account_email]
}
