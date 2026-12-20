provider "google" {
  project = var.project_id
  region  = var.region

  default_labels = {
    app        = "tagwuid"
    env        = local.env
    managed_by = "terraform"
  }
}

# Credentials come from the CLOUDFLARE_API_TOKEN environment variable
# (GitHub Environment secret); never from a file or variable.
provider "cloudflare" {}
