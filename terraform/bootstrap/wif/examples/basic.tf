terraform {
  required_version = "= 1.17.3"
}

module "wif" {
  source = "../"

  project_id = "tagwuid-dev"
}
