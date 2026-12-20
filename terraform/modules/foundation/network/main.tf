# VPC, regional subnet and private service access (Z6).
# Cloud SQL (private IP only, D4) and Memorystore attach to the reserved ranges;
# api and worker reach them through Direct VPC egress on the subnet. live and ml
# do not use the VPC.

locals {
  labels = {
    app        = "tagwuid"
    env        = var.env
    component  = "network"
    managed_by = "terraform"
  }
}

resource "google_compute_network" "main" {
  project                 = var.project_id
  name                    = var.network_name
  auto_create_subnetworks = false
  routing_mode            = "GLOBAL"
}

resource "google_compute_subnetwork" "main" {
  project                  = var.project_id
  name                     = var.subnet_name
  region                   = var.region
  network                  = google_compute_network.main.id
  ip_cidr_range            = var.subnet_cidr
  private_ip_google_access = true
}

resource "google_compute_global_address" "private_services" {
  project       = var.project_id
  name          = var.private_services_range_name
  purpose       = "VPC_PEERING"
  address_type  = "INTERNAL"
  prefix_length = 24
  network       = google_compute_network.main.id
  labels        = local.labels
}

resource "google_compute_global_address" "private_services_extra" {
  project       = var.project_id
  name          = "${var.network_name}-private-services-extra"
  purpose       = "VPC_PEERING"
  address_type  = "INTERNAL"
  prefix_length = var.private_services_prefix_length
  network       = google_compute_network.main.id
  labels        = local.labels
}

resource "google_service_networking_connection" "private_services" {
  network = google_compute_network.main.id
  service = "servicenetworking.googleapis.com"
  reserved_peering_ranges = [
    google_compute_global_address.private_services.name,
    google_compute_global_address.private_services_extra.name,
  ]

  # Removing the peering fails while Cloud SQL or Redis still use it; abandon it
  # on destroy instead of blocking the whole destroy.
  deletion_policy = "ABANDON"
}
