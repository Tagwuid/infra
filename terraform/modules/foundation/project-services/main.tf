# Enables the Google APIs every other module needs. The project itself and its
# billing link are created by hand (decision D2) and are never managed here.
resource "google_project_service" "enabled" {
  for_each = var.enabled_services

  project = var.project_id
  service = each.value

  # Never disable an API on destroy or when it leaves this list: other stacks
  # (bootstrap, data, compute) may still depend on it.
  disable_on_destroy         = false
  disable_dependent_services = false
}
