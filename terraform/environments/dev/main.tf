# Wires the dev environment in the dependency order of the team plan (section 1):
#
#   project-services
#    ├─ network ──────┬─ cloud-sql
#    │                └─ redis
#    ├─ service-accounts ─ secrets
#    │        └─────────── cloud-tasks (A5)
#    ├─ artifact-registry
#    └─ r2 / cdn (Cloudflare)
#                 ▼
#   cloud-run-service: ml -> worker -> api, live -> api   (compute.tf)
#
# Modules talk only through outputs (rule 4). Every GCP module waits for the APIs.

locals {
  env          = "dev"
  state_bucket = coalesce(var.state_bucket, "${var.project_id}-tfstate")

  plan_email = try(data.terraform_remote_state.wif.outputs.plan_service_account_email, null)

  labels = {
    app        = "tagwuid"
    env        = local.env
    managed_by = "terraform"
  }
}

# The WIF pool is created by the bootstrap stack; read its name instead of copying it.
data "terraform_remote_state" "wif" {
  backend = "gcs"

  config = {
    bucket = local.state_bucket
    prefix = "bootstrap/wif"
  }

  defaults = {
    pool_name                  = null
    plan_service_account_email = null
  }
}

module "project_services" {
  source = "../../modules/foundation/project-services"

  project_id = var.project_id
}

module "network" {
  source     = "../../modules/foundation/network"
  depends_on = [module.project_services]

  project_id                     = var.project_id
  env                            = local.env
  region                         = var.region
  network_name                   = var.network_name
  subnet_name                    = var.subnet_name
  subnet_cidr                    = var.subnet_cidr
  private_services_range_name    = var.private_services_range_name
  private_services_prefix_length = var.private_services_prefix_length
}

module "service_accounts" {
  source     = "../../modules/foundation/service-accounts"
  depends_on = [module.project_services]

  project_id                   = var.project_id
  github_wif_pool_name         = data.terraform_remote_state.wif.outputs.pool_name
  grant_project_level_enqueuer = false # the cloud-tasks module grants it on the queue
}

module "secrets" {
  source     = "../../modules/foundation/secrets"
  depends_on = [
    module.project_services,
    module.service_accounts,
  ]

  project_id        = var.project_id
  env               = local.env
  replica_locations = [var.region]
  accessor_emails = {
    api    = module.service_accounts.api_email
    worker = module.service_accounts.worker_email
  }
}

# sa-terraform-plan must read the one secret version Terraform manages
# (REDIS_AUTH, written by the redis module) to refresh it. No other secret.
resource "google_secret_manager_secret_iam_member" "terraform_plan_redis_auth" {
  count = local.plan_email == null ? 0 : 1

  project   = var.project_id
  secret_id = module.secrets.redis_auth_secret_id
  role      = "roles/secretmanager.secretAccessor"
  member    = "serviceAccount:${local.plan_email}"
}

module "artifact_registry" {
  source     = "../../modules/foundation/artifact-registry"
  depends_on = [
    module.project_services,
    module.service_accounts,
  ]

  project_id               = var.project_id
  env                      = local.env
  region                   = var.region
  ci_service_account_email = module.service_accounts.ci_email
}

# ---------------------------------------------------------------- data (Abdo)

module "cloud_sql" {
  source = "../../modules/data/cloud-sql"
  # network_id already waits for the private service access peering.
  depends_on = [module.project_services, module.network]

  name                = var.cloud_sql_instance_name
  region              = var.region
  network_id          = module.network.network_id
  tier                = var.cloud_sql_tier
  db_name             = var.database_name
  disk_size_gb        = var.cloud_sql_disk_size_gb
  high_availability   = false
  deletion_protection = false # dev only (docs/decisions/cloud-sql.md)
}

module "redis" {
  source     = "../../modules/data/redis"
  depends_on = [
    module.project_services,
    module.network,
    module.secrets,
  ]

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

  labels = merge(local.labels, { component = "redis" })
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

# The zone must be Active in Cloudflare first (docs/decisions/domain.md).
module "cdn" {
  source = "../../modules/data/cdn"
  depends_on = [module.r2]

  account_id         = var.cloudflare_account_id
  zone_id            = var.cdn_zone_id
  public_bucket_name = module.r2.public_bucket_name
  public_domain      = var.cdn_domain
  enabled            = true
  minimum_tls        = "1.2"
}

# ---------------------------------------------------------------- tasks (Abdo, A5)
# TODO-CONFIRM (backend team): retry, rate and timeout values.
module "cloud_tasks" {
  source     = "../../modules/tasks/cloud-tasks"
  depends_on = [
    module.project_services,
    module.service_accounts,
  ]

  project_id                = var.project_id
  location                  = var.region
  queue_name                = "analysis-jobs"
  api_service_account_email = module.service_accounts.api_email

  worker_timeout_seconds    = 540 # same as the worker service in compute.tf
  dispatch_deadline_seconds = 600

  retry_config = {
    max_attempts               = 5
    max_retry_duration_seconds = 3600
    min_backoff_seconds        = 10
    max_backoff_seconds        = 300
    max_doublings              = 5
  }

  rate_limits = {
    max_dispatches_per_second = 5
    max_concurrent_dispatches = 3
  }
}
