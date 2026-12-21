terraform {
  required_version = "= 1.17.3"
}

module "project_services" {
  source = "../"

  project_id = "tagwuid-dev"
}
