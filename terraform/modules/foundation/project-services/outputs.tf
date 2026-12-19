output "enabled_services" {
  description = "Set of API services enabled for the project."
  value       = sort(var.enabled_services)
}
