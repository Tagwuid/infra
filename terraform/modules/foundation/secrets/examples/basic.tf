module "secrets" {
  source = "../"

  project_id = "tagwuid-dev"
  accessor_emails = {
    api    = "sa-api@tagwuid-dev.iam.gserviceaccount.com"
    worker = "sa-worker@tagwuid-dev.iam.gserviceaccount.com"
  }
}
