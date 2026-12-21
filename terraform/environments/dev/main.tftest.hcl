mock_provider "google" {
  mock_resource "google_compute_network" {
    defaults = {
      id = "projects/tagwuid-dev/global/networks/tagwuid-dev-vpc"
    }
  }
  mock_resource "google_service_account" {
    defaults = {
      name   = "projects/tagwuid-dev/serviceAccounts/sa-mock@tagwuid-dev.iam.gserviceaccount.com"
      member = "serviceAccount:sa-mock@tagwuid-dev.iam.gserviceaccount.com"
      email  = "sa-mock@tagwuid-dev.iam.gserviceaccount.com"
    }
  }
}

mock_provider "cloudflare" {}

override_data {
  target = data.terraform_remote_state.wif
  values = {
    outputs = {
      pool_name                  = "projects/123456789/locations/global/workloadIdentityPools/tagwuid-github"
      plan_service_account_email = "sa-terraform-plan@tagwuid-dev.iam.gserviceaccount.com"
    }
  }
}

variables {
  project_id            = "tagwuid-dev"
  cloudflare_account_id = "00000000000000000000000000000000"
  cdn_zone_id           = "00000000000000000000000000000000"
  cdn_domain            = "cdn.example.com"
}

run "dev_wiring_is_complete" {
  command = apply

  assert {
    condition     = toset(keys(output.service_account_emails)) == toset(["api", "worker", "ml", "live", "task_invoker", "ci"])
    error_message = "All six service accounts must reach the environment."
  }

  assert {
    condition     = contains(keys(output.secret_ids), "TICKET_SIGNING_KEY") && contains(keys(output.secret_ids), "DATABASE_URL")
    error_message = "The secrets module must be wired."
  }

  assert {
    condition     = toset(keys(output.image_repositories)) == toset(["backend", "ai", "live"])
    error_message = "Artifact Registry must be wired."
  }

  assert {
    condition     = output.redis_auth_secret_id == output.secret_ids["REDIS_AUTH"]
    error_message = "redis must receive the REDIS_AUTH container from the secrets module."
  }

  assert {
    condition     = output.network_id == "projects/tagwuid-dev/global/networks/tagwuid-dev-vpc"
    error_message = "network_id must flow from the network module."
  }

  assert {
    condition     = toset(keys(output.service_urls)) == toset(["api", "worker", "ml", "live"])
    error_message = "All four Cloud Run services must be wired."
  }

  assert {
    condition     = local.state_bucket == "tagwuid-dev-tfstate"
    error_message = "The state bucket must default to <project-id>-tfstate."
  }
}

run "plan_identity_reads_only_redis_auth" {
  command = apply

  assert {
    condition     = google_secret_manager_secret_iam_member.terraform_plan_redis_auth[0].secret_id == module.secrets.redis_auth_secret_id
    error_message = "sa-terraform-plan may only read the REDIS_AUTH secret."
  }
}

run "other_project_is_rejected" {
  command = plan

  variables {
    project_id = "tagwuid-prod"
  }

  expect_failures = [var.project_id]
}

run "invalid_cloudflare_id_is_rejected" {
  command = plan

  variables {
    cloudflare_account_id = "not-an-id"
  }

  expect_failures = [var.cloudflare_account_id]
}
