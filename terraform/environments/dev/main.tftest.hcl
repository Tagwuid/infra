mock_provider "google" {
  override_resource {
    target = module.network.google_compute_network.main
    values = {
      id        = "projects/tagwuid-dev/global/networks/tagwuid-vpc"
      name      = "tagwuid-vpc"
      self_link = "https://www.googleapis.com/compute/v1/projects/tagwuid-dev/global/networks/tagwuid-vpc"
    }
  }
}

mock_provider "cloudflare" {}

run "dev_wiring" {
  variables {
    project_id             = "tagwuid-dev"
    cloud_sql_tier         = "db-custom-1-3840"
    cloudflare_account_id  = "00000000000000000000000000000000"
    cdn_zone_id            = "00000000000000000000000000000000"
    cdn_domain             = "cdn.example.com"
    r2_private_bucket_name = "tagwuid-dev-private-audio"
    r2_public_bucket_name  = "tagwuid-dev-public-assets"
  }

  assert {
    condition     = module.project_services.enabled_services != null
    error_message = "Project services module must be wired."
  }

  assert {
    condition     = module.network.network_id != null
    error_message = "Network output must be wired to the dev environment."
  }

  assert {
    condition     = module.service_accounts.service_account_emails != null
    error_message = "All service-account emails must be available to the environment."
  }

  assert {
    condition     = module.artifact_registry.registry_path != null
    error_message = "Artifact Registry path must be available."
  }

  assert {
    condition     = module.secrets.ticket_signing_key_secret_id != null
    error_message = "The ticket private-key secret must be wired."
  }
}
