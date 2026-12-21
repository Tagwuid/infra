mock_provider "google" {}

variables {
  project_id = "tagwuid-dev"
  accessor_emails = {
    api    = "sa-api@tagwuid-dev.iam.gserviceaccount.com"
    worker = "sa-worker@tagwuid-dev.iam.gserviceaccount.com"
  }
}

run "secret_matrix" {
  command = plan

  assert {
    condition = length(setsubtract([
      "DATABASE_URL", "REDIS_AUTH", "REDIS_CA", "TICKET_SIGNING_KEY", "R2_ACCESS_KEY_ID",
      "R2_SECRET_ACCESS_KEY", "R2_ENDPOINT", "SUPABASE_URL", "SUPABASE_ANON_KEY", "SUPABASE_SERVICE_ROLE_KEY",
      "PUSH_NOTIFICATION_TOKEN",
    ], keys(google_secret_manager_secret.this))) == 0
    error_message = "Every secret listed in Z8 must exist."
  }

  assert {
    condition     = [for k, b in google_secret_manager_secret_iam_member.accessor : k if startswith(k, "TICKET_SIGNING_KEY/")] == ["TICKET_SIGNING_KEY/api"]
    error_message = "Only sa-api may read TICKET_SIGNING_KEY."
  }

  assert {
    condition     = alltrue([for b in google_secret_manager_secret_iam_member.accessor : b.role == "roles/secretmanager.secretAccessor"])
    error_message = "Bindings must be secretAccessor (read), nothing broader."
  }

  assert {
    condition     = alltrue([for b in google_secret_manager_secret_iam_member.accessor : contains(["serviceAccount:sa-api@tagwuid-dev.iam.gserviceaccount.com", "serviceAccount:sa-worker@tagwuid-dev.iam.gserviceaccount.com"], b.member)])
    error_message = "Only api and worker may read secrets; ml and live never."
  }

  assert {
    condition     = alltrue([for s in google_secret_manager_secret.this : alltrue([for k in ["app", "env", "component", "managed_by"] : contains(keys(s.labels), k)])])
    error_message = "Labels app, env, component and managed_by are required."
  }

  assert {
    condition     = alltrue([for s in google_secret_manager_secret.this : length(s.replication[0].auto) == 0 && s.replication[0].user_managed[0].replicas[0].location == "europe-west1"])
    error_message = "Payloads must stay in europe-west1 (D1)."
  }
}

run "ml_or_live_cannot_be_accessors" {
  command = plan

  variables {
    accessor_emails = {
      api    = "sa-api@tagwuid-dev.iam.gserviceaccount.com"
      worker = "sa-worker@tagwuid-dev.iam.gserviceaccount.com"
      live   = "sa-live@tagwuid-dev.iam.gserviceaccount.com"
    }
  }

  expect_failures = [var.accessor_emails]
}

run "ticket_key_cannot_be_shared_with_worker" {
  command = plan

  variables {
    secrets = {
      DATABASE_URL         = { description = "x", accessors = ["api", "worker"] }
      REDIS_AUTH           = { description = "x", accessors = ["api", "worker"] }
      R2_ACCESS_KEY_ID     = { description = "x", accessors = ["api", "worker"] }
      R2_SECRET_ACCESS_KEY = { description = "x", accessors = ["api", "worker"] }
      TICKET_SIGNING_KEY   = { description = "x", accessors = ["api", "worker"] }
    }
  }

  expect_failures = [var.secrets]
}

run "lowercase_names_are_rejected" {
  command = plan

  variables {
    secrets = {
      DATABASE_URL         = { description = "x", accessors = ["api"] }
      REDIS_AUTH           = { description = "x", accessors = ["api"] }
      R2_ACCESS_KEY_ID     = { description = "x", accessors = ["api"] }
      R2_SECRET_ACCESS_KEY = { description = "x", accessors = ["api"] }
      TICKET_SIGNING_KEY   = { description = "x", accessors = ["api"] }
      "tajweed-dev-redis"  = { description = "x", accessors = ["api"] }
    }
  }

  expect_failures = [var.secrets]
}
