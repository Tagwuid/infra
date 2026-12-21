# Partial GCS backend; the state bucket exists already (Z2):
#   terraform init -backend-config="bucket=tagwuid-dev-tfstate"
terraform {
  backend "gcs" {
    prefix = "bootstrap/wif"
  }
}
