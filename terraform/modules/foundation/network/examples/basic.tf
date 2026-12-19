module "network" {
  source = "../"

  project_id                  = "tagwuid-dev"
  network_name                = "tagwuid-vpc"
  subnet_name                 = "tagwuid-subnet"
  region                      = "europe-west1"
  subnet_cidr                 = "10.10.0.0/24"
  private_services_range_name = "tagwuid-private-services"
}
