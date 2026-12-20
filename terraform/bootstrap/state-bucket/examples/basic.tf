terraform {
  required_version = "= 1.17.3"
}

module "state_bucket" {
  source = "../"

  project_id = "tagwuid-dev"
}
