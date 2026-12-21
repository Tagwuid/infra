# Secret values that come from resources created by this stack, so nobody types them.
# They are stored in the Terraform state (private bucket), like REDIS_AUTH.
# R2 keys are added by hand: gcloud secrets versions add NAME --data-file=-

resource "random_password" "db" {
  length  = 32
  special = false # safe inside a URL
}

resource "google_sql_user" "app" {
  project  = var.project_id
  instance = module.cloud_sql.instance_name
  name     = "app"
  password = random_password.db.result
}

# Connects through the Cloud SQL socket that Cloud Run mounts at /cloudsql.
resource "google_secret_manager_secret_version" "database_url" {
  secret      = module.secrets.secret_ids["DATABASE_URL"]
  secret_data = "postgresql://${google_sql_user.app.name}:${random_password.db.result}@localhost/${module.cloud_sql.db_name}?host=/cloudsql/${module.cloud_sql.connection_name}"
}

resource "google_secret_manager_secret_version" "redis_ca" {
  secret      = module.secrets.redis_ca_secret_id
  secret_data = join("\n", module.redis.server_ca_certs)
}

resource "google_secret_manager_secret_version" "r2_endpoint" {
  secret      = module.secrets.secret_ids["R2_ENDPOINT"]
  secret_data = module.r2.endpoint
}
