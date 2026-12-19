module "project_services" {
  source = "../../modules/foundation/project-services"

  project_id = var.project_id
}

module "service_accounts" {
  source = "../../modules/foundation/service-accounts"

  project_id = var.project_id
}

module "network" {
  source = "../../modules/foundation/network"

  project_id                     = var.project_id
  env                            = "dev"
  network_name                   = var.network_name
  subnet_name                    = var.subnet_name
  region                         = var.region
  subnet_cidr                    = var.subnet_cidr
  private_services_range_name    = var.private_services_range_name
  private_services_prefix_length = var.private_services_prefix_length
}

module "secrets" {
  source = "../../modules/foundation/secrets"

  project_id                          = var.project_id
  env                                 = "dev"
  database_url_secret_id              = var.database_url_secret_id
  redis_auth_secret_id                = var.redis_auth_secret_id
  redis_ca_secret_id                  = var.redis_ca_secret_id
  ticket_signing_key_secret_id        = var.ticket_signing_key_secret_id
  cloud_sql_db_user_secret_id         = var.cloud_sql_db_user_secret_id
  cloud_sql_db_password_secret_id     = var.cloud_sql_db_password_secret_id
  r2_access_key_id_secret_id          = var.r2_access_key_id_secret_id
  r2_secret_access_key_secret_id      = var.r2_secret_access_key_secret_id
  supabase_url_secret_id              = var.supabase_url_secret_id
  supabase_anon_key_secret_id         = var.supabase_anon_key_secret_id
  supabase_service_role_key_secret_id = var.supabase_service_role_key_secret_id
  push_notification_token_secret_id   = var.push_notification_token_secret_id
  api_service_account_email           = module.service_accounts.api_email
  worker_service_account_email        = module.service_accounts.worker_email
}

module "artifact_registry" {
  source = "../../modules/foundation/artifact-registry"

  project_id               = var.project_id
  region                   = var.region
  ci_service_account_email = module.service_accounts.ci_email
}

module "cloud_sql" {
  source = "../../modules/data/cloud-sql"

  depends_on = [module.network]

  name                = var.cloud_sql_instance_name
  region              = var.region
  network_id          = module.network.network_id
  tier                = var.cloud_sql_tier
  db_name             = var.database_name
  disk_size_gb        = var.cloud_sql_disk_size_gb
  high_availability   = false
  deletion_protection = false
}

module "redis" {
  source = "../../modules/data/redis"

  depends_on = [module.network]

  project_id          = var.project_id
  name                = var.redis_name
  region              = var.region
  network_id          = module.network.network_id
  auth_secret_id      = module.secrets.redis_auth_secret_id
  tier                = "BASIC"
  memory_size_gb      = 1
  redis_version       = "REDIS_7_0"
  connect_mode        = "PRIVATE_SERVICE_ACCESS"
  deletion_protection = false

  labels = {
    app        = "tagwuid"
    env        = "dev"
    component  = "redis"
    managed_by = "terraform"
  }
}

module "r2" {
  source = "../../modules/data/r2"

  account_id          = var.cloudflare_account_id
  private_bucket_name = var.r2_private_bucket_name
  public_bucket_name  = var.r2_public_bucket_name
  jurisdiction        = var.r2_jurisdiction
  location            = var.r2_location
  storage_class       = var.r2_storage_class

  private_lifecycle_enabled = var.r2_private_lifecycle_enabled
  private_retention_days    = var.r2_private_retention_days
  public_lifecycle_enabled  = var.r2_public_lifecycle_enabled
  public_retention_days     = var.r2_public_retention_days

  private_bucket_delete_private_objects_after_retention_enabled = var.r2_private_lifecycle_rule_enabled
  public_bucket_delete_public_objects_after_retention_enabled   = var.r2_public_lifecycle_rule_enabled
}

module "cdn" {
  source = "../../modules/data/cdn"

  account_id         = var.cloudflare_account_id
  zone_id            = var.cdn_zone_id
  public_bucket_name = module.r2.public_bucket_name
  public_domain      = var.cdn_domain
  enabled            = true
  minimum_tls        = "1.2"
}

# TODO-CONFIRM: Hager's cloud-run-service and H3-H6 modules do not exist yet.
# Wire api, worker, ml, and live in plan dependency order after Hager interfaces exist.
