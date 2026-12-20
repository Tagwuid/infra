terraform {
  required_version = "= 1.17.3"
}

module "artifact_registry" {
  source = "../"

  project_id               = "tagwuid-dev"
  ci_service_account_email = "sa-ci1@tagwuid-dev.iam.gserviceaccount.com"
}
