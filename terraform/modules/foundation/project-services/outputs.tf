output "enabled_services" {
  description = "Sorted list of enabled API names. Read from the resources, so anything that references this output waits until the APIs are enabled."
  value       = sort([for s in google_project_service.enabled : s.service])
}
