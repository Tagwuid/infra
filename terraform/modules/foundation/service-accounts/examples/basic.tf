terraform {
  required_version = "= 1.17.3"
}

module "service_accounts" {
  source = "../"

  project_id           = "tagwuid-dev"
  github_wif_pool_name = "projects/123456789/locations/global/workloadIdentityPools/tagwuid-github"
}
