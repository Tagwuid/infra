module "secrets" {
  source = "../"

  project_id                   = "tagwuid-dev"
  api_service_account_email    = "sa-api@tagwuid-dev.iam.gserviceaccount.com"
  worker_service_account_email = "sa-worker@tagwuid-dev.iam.gserviceaccount.com"
}
