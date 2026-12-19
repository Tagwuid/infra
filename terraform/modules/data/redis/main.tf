resource "google_redis_instance" "main" {
  project        = var.project_id
  name           = var.name
  region         = var.region
  tier           = var.tier
  memory_size_gb = var.memory_size_gb
  redis_version  = var.redis_version
  display_name   = var.name

  authorized_network = var.network_id
  connect_mode       = var.connect_mode

  auth_enabled            = true
  transit_encryption_mode = "SERVER_AUTHENTICATION"

  deletion_protection = var.deletion_protection
  labels              = var.labels
}

# Store the Redis AUTH string in Secret Manager
resource "google_secret_manager_secret_version" "redis_auth" {
  secret      = var.auth_secret_id
  secret_data = google_redis_instance.main.auth_string
}