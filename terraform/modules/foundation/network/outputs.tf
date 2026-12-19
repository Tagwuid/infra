output "network_id" {
  description = "Self-link of the VPC network."
  value       = google_compute_network.main.id
  depends_on  = [google_service_networking_connection.private_services]
}

output "network_name" {
  description = "Name of the VPC network."
  value       = google_compute_network.main.name
}

output "subnet_id" {
  description = "Self-link of the regional subnet."
  value       = google_compute_subnetwork.main.self_link
}

output "private_services_range_name" {
  description = "Name of the range reserved for Private Service Access."
  value       = google_compute_global_address.private_services.name
}

output "private_services_extra_range_name" {
  description = "Name of the extra reserved range for Private Service Access."
  value       = google_compute_global_address.private_services_extra.name
}
