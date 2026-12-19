terraform {
  required_version = "= 1.17.3"

  required_providers {
    cloudflare = {
      source  = "cloudflare/cloudflare"
      version = "= 5.30.0"
    }
    google = {
      source  = "hashicorp/google"
      version = "= 8.12.0"
    }
  }

  backend "gcs" {
    bucket = "tagwuid-dev-tfstate"
    prefix = "dev"
  }
}

provider "google" {
  project = var.project_id
  region  = var.region
}

provider "cloudflare" {}
