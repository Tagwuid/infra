mock_provider "google" {}

variables {
  project_id                  = "tagwuid-dev"
  network_name                = "tagwuid-dev-vpc"
  subnet_name                 = "tagwuid-dev-subnet"
  subnet_cidr                 = "10.10.0.0/24"
  private_services_range_name = "tagwuid-dev-private-services"
}

run "network_is_private_and_labelled" {
  command = plan

  assert {
    condition     = google_compute_network.main.auto_create_subnetworks == false
    error_message = "The VPC must be custom mode."
  }

  assert {
    condition     = google_compute_subnetwork.main.private_ip_google_access == true
    error_message = "Private Google Access must be on."
  }

  assert {
    condition     = google_compute_subnetwork.main.region == "europe-west1"
    error_message = "The subnet must default to europe-west1 (D1)."
  }

  assert {
    condition     = google_compute_global_address.private_services.purpose == "VPC_PEERING" && google_compute_global_address.private_services_extra.purpose == "VPC_PEERING"
    error_message = "Reserved ranges must be for VPC peering (private service access)."
  }

  assert {
    condition     = google_service_networking_connection.private_services.service == "servicenetworking.googleapis.com" && length(google_service_networking_connection.private_services.reserved_peering_ranges) == 2
    error_message = "Private service access must use both reserved ranges."
  }

  assert {
    condition     = alltrue([for k in ["app", "env", "component", "managed_by"] : contains(keys(google_compute_global_address.private_services.labels), k)])
    error_message = "Labels app, env, component and managed_by are required."
  }
}

run "public_cidr_is_rejected" {
  command = plan
  variables {
    subnet_cidr = "8.8.8.0/24"
  }
  expect_failures = [var.subnet_cidr]
}

run "host_address_instead_of_network_is_rejected" {
  command = plan
  variables {
    subnet_cidr = "10.10.0.5/24"
  }
  expect_failures = [var.subnet_cidr]
}

run "too_small_subnet_is_rejected" {
  command = plan
  variables {
    subnet_cidr = "10.10.0.0/28"
  }
  expect_failures = [var.subnet_cidr]
}

run "garbage_cidr_is_rejected" {
  command = plan
  variables {
    subnet_cidr = "not-a-cidr"
  }
  expect_failures = [var.subnet_cidr]
}

run "rfc1918_172_range_is_accepted" {
  command = plan
  variables {
    subnet_cidr = "172.20.0.0/24"
  }
}

run "other_region_is_rejected" {
  command = plan
  variables {
    region = "us-central1"
  }
  expect_failures = [var.region]
}
