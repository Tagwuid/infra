mock_provider "google" {}

run "required_apis" {
  variables {
    project_id = "tagwuid-dev"
  }

  assert {
    condition     = google_project_service.enabled["run.googleapis.com"].disable_on_destroy == false
    error_message = "run.googleapis.com must have disable_on_destroy=false."
  }

  assert {
    condition     = contains(var.enabled_services, "secretmanager.googleapis.com")
    error_message = "Secret Manager API must be enabled."
  }
}
