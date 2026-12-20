# Remote state in the bootstrap bucket. The bucket is passed at init time so a
# D2-suffixed project needs no code change:
#   terraform init -backend-config="bucket=<project-id>-tfstate"
# Applied only by .github/workflows/terraform-apply.yml (rule 7).
terraform {
  backend "gcs" {
    prefix = "environments/dev"
  }
}
