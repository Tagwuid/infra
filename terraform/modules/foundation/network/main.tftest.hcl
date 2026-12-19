mock_provider "google" {}

run "network_security_and_labels" {
  variables {
    project_id                  = "tagwuid-dev"
    network_name                = "tagwuid-vpc"
    subnet_name                 = "tagwuid-subnet"
    region                      = "europe-west1"
    subnet_cidr                 = "10.10.0.0/24"
    private_services_range_name = "tagwuid-private-services"
  }

  assert {
    condition     = google_compute_network.main.auto_create_subnetworks == false
    error_message = "The VPC must use custom mode."
  }

  assert {
    condition     = google_compute_subnetwork.main.private_ip_google_access == true
    error_message = "Private Google Access must be enabled."
  }

  assert {
    condition     = google_compute_subnetwork.main.region == "europe-west1"
    error_message = "The subnet must be in europe-west1."
  }

  assert {
    condition     = google_compute_subnetwork.main.ip_cidr_range == "10.10.0.0/24"
    error_message = "The dev subnet must remain /24."
  }

  assert {
    condition     = google_compute_global_address.private_services.prefix_length == 24
    error_message = "Private Service Access range must use /24 by default."
  }
}
