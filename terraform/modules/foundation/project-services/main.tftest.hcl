mock_provider "google" {}

variables {
  project_id = "tagwuid-dev"
}

run "every_api_is_kept_on_destroy" {
  command = plan

  assert {
    condition     = alltrue([for s in google_project_service.enabled : s.disable_on_destroy == false && s.disable_dependent_services == false])
    error_message = "No API may be disabled on destroy."
  }

  assert {
    condition = length(setsubtract([
      "run.googleapis.com", "secretmanager.googleapis.com", "servicenetworking.googleapis.com",
      "sqladmin.googleapis.com", "redis.googleapis.com", "artifactregistry.googleapis.com",
      "cloudtasks.googleapis.com", "iamcredentials.googleapis.com", "sts.googleapis.com",
    ], keys(google_project_service.enabled))) == 0
    error_message = "An API required by the plan's modules is missing."
  }
}

run "suffixed_project_id_is_allowed" {
  command = plan

  variables {
    project_id = "tagwuid-dev-4821"
  }
}

run "foreign_project_id_is_rejected" {
  command = plan

  variables {
    project_id = "my-other-project"
  }

  expect_failures = [var.project_id]
}

run "terraform_bootstrap_apis_cannot_be_removed" {
  command = plan

  variables {
    enabled_services = ["run.googleapis.com"]
  }

  expect_failures = [var.enabled_services]
}
