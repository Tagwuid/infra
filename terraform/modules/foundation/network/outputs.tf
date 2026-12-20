output "network_id" {
  description = "VPC ID (projects/<p>/global/networks/<name>). Waits for the private service access peering, so Cloud SQL and Redis that use it are created after the peering."
  value       = google_compute_network.main.id
  depends_on  = [google_service_networking_connection.private_services]
}

output "network_name" {
  description = "VPC name (input network of Cloud Run Direct VPC egress)."
  value       = google_compute_network.main.name
}

output "network_self_link" {
  description = "VPC self-link URL."
  value       = google_compute_network.main.self_link
}

output "subnet_id" {
  description = "Subnet self-link URL (kept as self-link for the existing interface)."
  value       = google_compute_subnetwork.main.self_link
}

output "subnet_name" {
  description = "Subnet name (input subnetwork of Cloud Run Direct VPC egress)."
  value       = google_compute_subnetwork.main.name
}

output "private_services_range_name" {
  description = "Name of the first reserved private service access range."
  value       = google_compute_global_address.private_services.name
}

output "private_services_extra_range_name" {
  description = "Name of the second reserved private service access range."
  value       = google_compute_global_address.private_services_extra.name
}
