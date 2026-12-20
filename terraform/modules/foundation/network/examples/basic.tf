terraform {
  required_version = "= 1.17.3"
}

module "network" {
  source = "../"

  project_id                  = "tagwuid-dev"
  network_name                = "tagwuid-dev-vpc"
  subnet_name                 = "tagwuid-dev-subnet"
  subnet_cidr                 = "10.10.0.0/24"
  private_services_range_name = "tagwuid-dev-private-services"
}
