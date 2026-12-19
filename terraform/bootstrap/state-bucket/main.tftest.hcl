mock_provider "google" {}

run "state_bucket_security" {
  variables {
    project_id = "tagwuid-dev"
  }

  assert {
    condition     = google_storage_bucket.terraform_state.uniform_bucket_level_access == true
    error_message = "Uniform bucket-level access must be enabled."
  }

  assert {
    condition     = google_storage_bucket.terraform_state.public_access_prevention == "enforced"
    error_message = "Public access prevention must be enforced."
  }

  assert {
    condition     = google_storage_bucket.terraform_state.versioning[0].enabled == true
    error_message = "Object versioning must be enabled."
  }
}
