mock_provider "google" {}

variables {
  project_id = "tagwuid-dev"
}

run "state_bucket_is_private_versioned_and_protected" {
  command = plan

  assert {
    condition     = google_storage_bucket.terraform_state.name == "tagwuid-dev-tfstate"
    error_message = "The bucket must be named <project-id>-tfstate (rule 6.2)."
  }

  assert {
    condition     = google_storage_bucket.terraform_state.public_access_prevention == "enforced"
    error_message = "Public access prevention must be enforced."
  }

  assert {
    condition     = google_storage_bucket.terraform_state.uniform_bucket_level_access == true
    error_message = "Uniform bucket-level access must be on (no object ACLs)."
  }

  assert {
    condition     = google_storage_bucket.terraform_state.versioning[0].enabled == true
    error_message = "Object versioning must be on so a corrupted state can be restored."
  }

  assert {
    condition     = google_storage_bucket.terraform_state.force_destroy == false
    error_message = "force_destroy must stay false."
  }

  assert {
    condition     = alltrue([for k in ["app", "env", "component", "managed_by"] : contains(keys(google_storage_bucket.terraform_state.labels), k)])
    error_message = "Labels app, env, component and managed_by are required."
  }

  assert {
    condition     = alltrue(flatten([for rule in slice(google_storage_bucket.terraform_state.lifecycle_rule, 2, length(google_storage_bucket.terraform_state.lifecycle_rule)) : [for condition in rule.condition : condition.with_state == "ARCHIVED"]]))
    error_message = "Terraform state lifecycle rules must only delete archived versions."
  }

  assert {
    condition = length(flatten([
      for rule in google_storage_bucket.terraform_state.lifecycle_rule : [
        for condition in rule.condition : condition
        if condition.with_state == "LIVE" && condition.age == 7 && try(condition.matches_prefix[0], "") == "tfplans/"
      ]
    ])) == 1
    error_message = "Live saved plans must expire after 7 days, without affecting state objects."
  }

  assert {
    condition = length(flatten([
      for rule in google_storage_bucket.terraform_state.lifecycle_rule : [
        for condition in rule.condition : condition
        if condition.with_state == "ARCHIVED" && condition.days_since_noncurrent_time == 1 && try(condition.matches_prefix[0], "") == "tfplans/"
      ]
    ])) == 1
    error_message = "Noncurrent saved plans must expire after 1 day."
  }
}

run "suffixed_project_gets_matching_bucket" {
  command = plan

  variables {
    project_id = "tagwuid-dev-4821"
  }

  assert {
    condition     = google_storage_bucket.terraform_state.name == "tagwuid-dev-4821-tfstate"
    error_message = "The bucket name must follow the project ID."
  }
}

run "other_regions_are_rejected" {
  command = plan

  variables {
    region = "us-central1"
  }

  expect_failures = [var.region]
}
