resource "google_project_service" "enabled" {
  for_each = var.enabled_services

  project                    = var.project_id
  service                    = each.value
  disable_on_destroy         = false
  disable_dependent_services = false
}
