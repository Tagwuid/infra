mock_provider "google" {
  mock_resource "google_iam_workload_identity_pool" {
    defaults = {
      name = "projects/123456789/locations/global/workloadIdentityPools/tagwuid-github"
    }
  }
  mock_resource "google_service_account" {
    defaults = {
      name   = "projects/tagwuid-dev/serviceAccounts/sa@tagwuid-dev.iam.gserviceaccount.com"
      member = "serviceAccount:sa@tagwuid-dev.iam.gserviceaccount.com"
    }
  }
}

variables {
  project_id = "tagwuid-dev"
}

run "provider_only_accepts_tagwuid_repositories" {
  command = plan

  assert {
    condition     = strcontains(google_iam_workload_identity_pool_provider.github.attribute_condition, "assertion.repository_owner == 'Tagwuid'")
    error_message = "The provider must require the Tagwuid organization."
  }

  assert {
    condition     = strcontains(google_iam_workload_identity_pool_provider.github.attribute_condition, "assertion.repository_owner_id == '368919551'")
    error_message = "The provider must pin the immutable organization ID."
  }

  assert {
    condition     = strcontains(google_iam_workload_identity_pool_provider.github.attribute_condition, "assertion.repository in ['Tagwuid/infra', 'Tagwuid/backend', 'Tagwuid/ai']")
    error_message = "Only infra, backend and ai may federate (no separate live repository, D6)."
  }

  assert {
    condition     = google_iam_workload_identity_pool_provider.github.oidc[0].issuer_uri == "https://token.actions.githubusercontent.com"
    error_message = "The issuer must be GitHub Actions."
  }
}

run "apply_identity_requires_infra_main_and_environment_dev" {
  command = apply

  assert {
    condition = alltrue([
      strcontains(google_iam_workload_identity_pool_provider.github.attribute_mapping["attribute.terraform_apply"], "assertion.repository == 'Tagwuid/infra'"),
      strcontains(google_iam_workload_identity_pool_provider.github.attribute_mapping["attribute.terraform_apply"], "assertion.ref == 'refs/heads/main'"),
      strcontains(google_iam_workload_identity_pool_provider.github.attribute_mapping["attribute.terraform_apply"], "assertion.sub.endsWith(':environment:dev')"),
    ])
    error_message = "attribute.terraform_apply must require repo infra, ref main and Environment dev."
  }

  assert {
    condition     = endswith(google_service_account_iam_member.terraform_apply_wif.member, "/attribute.terraform_apply/allowed")
    error_message = "Only principals with terraform_apply=allowed may impersonate the apply identity."
  }

  assert {
    condition     = endswith(google_service_account_iam_member.terraform_plan_wif.member, "/attribute.repository/Tagwuid/infra")
    error_message = "Only Tagwuid/infra may impersonate the plan identity (state can contain secrets)."
  }

  assert {
    condition     = length(google_service_account_iam_member.terraform_apply_wif.condition) == 0 && length(google_service_account_iam_member.terraform_plan_wif.condition) == 0
    error_message = "IAM Conditions cannot read token attributes; restrictions belong in the provider."
  }
}

run "plan_identity_is_read_only" {
  command = plan

  assert {
    condition     = alltrue([for r in keys(google_project_iam_member.terraform_plan) : !can(regex("(?i)(admin|editor|writer|owner|accessor|user$)", r)) && r != "roles/viewer"])
    error_message = "sa-terraform-plan may only hold read-only, non-primitive roles."
  }

  assert {
    condition     = !contains(keys(google_project_iam_member.terraform_plan), "roles/secretmanager.secretAccessor")
    error_message = "sa-terraform-plan must not read secret payloads."
  }

  assert {
    condition     = google_storage_bucket_iam_member.terraform_plan_state_read.role == "roles/storage.objectViewer"
    error_message = "sa-terraform-plan may only read state objects."
  }
}

run "apply_identity_has_no_primitive_roles_and_bounded_iam_admin" {
  command = plan

  assert {
    condition     = length(setintersection(keys(google_project_iam_member.terraform_apply), ["roles/owner", "roles/editor", "roles/viewer"])) == 0
    error_message = "No primitive roles."
  }

  assert {
    condition     = strcontains(google_project_iam_member.terraform_apply_project_iam.condition[0].expression, "modifiedGrantsByRole")
    error_message = "projectIamAdmin must be limited to the grantable runtime roles."
  }

  assert {
    condition     = !contains(keys(google_project_iam_member.terraform_apply), "roles/storage.admin")
    error_message = "Project-wide storage.admin is not needed; state access is bucket-level."
  }

  assert {
    condition     = google_storage_bucket_iam_member.terraform_apply_state_write.bucket == "tagwuid-dev-tfstate"
    error_message = "The state bucket must default to <project-id>-tfstate."
  }
}

run "module_roles_are_granted_by_default" {
  command = plan

  assert {
    condition     = contains(keys(google_project_iam_member.terraform_apply), "roles/run.admin") && contains(keys(google_project_iam_member.terraform_plan), "roles/run.viewer")
    error_message = "Cloud Run roles must be granted by default."
  }
}

run "monitoring_roles_are_disabled_by_default" {
  command = plan

  assert {
    condition     = !contains(keys(google_project_iam_member.terraform_plan), "roles/monitoring.viewer") && !contains(keys(google_project_iam_member.terraform_apply), "roles/monitoring.editor")
    error_message = "Monitoring roles must be disabled by default."
  }
}

run "monitoring_roles_can_be_enabled" {
  command = plan

  variables {
    enable_monitoring_roles = true
  }

  assert {
    condition     = contains(keys(google_project_iam_member.terraform_plan), "roles/monitoring.viewer") && contains(keys(google_project_iam_member.terraform_apply), "roles/monitoring.editor")
    error_message = "Enabling monitoring roles must grant the plan viewer and apply editor roles."
  }
}

run "plan_redis_role_has_one_permission" {
  command = plan

  assert {
    condition     = google_project_iam_custom_role.terraform_plan_redis_auth.permissions == toset(["redis.instances.getAuthString"])
    error_message = "The custom plan role must only read the Redis AUTH string."
  }
}

run "write_roles_cannot_be_given_to_plan" {
  command = plan

  variables {
    base_plan_roles = ["roles/editor"]
  }

  expect_failures = [var.base_plan_roles]
}
