# Partial GCS backend: pass the bucket at init time, e.g.
#   terraform init -backend-config="bucket=tagwuid-dev-tfstate"
# The very first apply runs before the bucket exists, with a local backend
# override (local_override.tf, git-ignored); see docs/operations/bootstrap.md.
terraform {
  backend "gcs" {
    prefix = "bootstrap/state-bucket"
  }
}
