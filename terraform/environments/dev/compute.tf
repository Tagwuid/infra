# Cloud Run services (ml -> worker -> api, live -> api).
# The defaults for images, ports, health paths, ticket key and live sizing are
# PLACEHOLDERS so the wiring can be applied with Google's hello image.
# TODO-CONFIRM them with the app teams before deploying real images.
# Secrets used by api and worker need a version before these services start.

# ---------------------------------------------------------------- compute (Hager: H2 module, H3-H6 values)
# Order (plan section 1): ml -> worker -> api, and live -> api. Values marked
# TODO-CONFIRM come from H1 (GPU), D8 (live sizing), D10 (timeouts) and H11
# (contracts) and must be decided before enabling.

variable "service_images" {
  description = "Image used on the FIRST apply only; later images are set by the deploy workflow and ignored by Terraform (rule 7). Defaults to Google's public placeholder."
  type        = map(string)
  default = {
    api    = "us-docker.pkg.dev/cloudrun/container/hello"
    worker = "us-docker.pkg.dev/cloudrun/container/hello"
    ml     = "us-docker.pkg.dev/cloudrun/container/hello"
    live   = "us-docker.pkg.dev/cloudrun/container/hello"
  }

  validation {
    condition     = toset(keys(var.service_images)) == toset(["api", "worker", "ml", "live"]) && alltrue([for i in values(var.service_images) : !endswith(i, ":latest")])
    error_message = "service_images needs api, worker, ml and live, and never :latest."
  }
}

variable "container_ports" {
  description = "TODO-CONFIRM (H11 contracts): port each container listens on."
  type        = map(number)
  default     = { api = 3000, worker = 8080, ml = 8080, live = 8080 }

  validation {
    condition     = toset(keys(var.container_ports)) == toset(["api", "worker", "ml", "live"])
    error_message = "container_ports needs api, worker, ml and live."
  }
}

variable "health_paths" {
  description = "TODO-CONFIRM (H8/H11): HTTP health path per service, used by startup probes and the deploy workflow."
  type        = map(string)
  default     = { api = "/health/live", worker = "/", ml = "/", live = "/" }

  validation {
    condition     = toset(keys(var.health_paths)) == toset(["api", "worker", "ml", "live"]) && alltrue([for p in values(var.health_paths) : startswith(p, "/")])
    error_message = "health_paths needs api, worker, ml and live, each starting with /."
  }
}

variable "ticket_public_key" {
  description = "Public key that live uses to verify session tickets (plain config, not a secret). The private half is the TICKET_SIGNING_KEY secret."
  type        = string
  default     = "REPLACE_WITH_PUBLIC_KEY"
}

variable "live_concurrency" {
  description = "TODO-CONFIRM (D8): concurrent WebSocket sessions per live instance."
  type        = number
  default     = 50
}

variable "ml_gpu_enabled" {
  description = "Attach the L4 GPU to ml. Set false to test the wiring without GPU quota or cost."
  type        = bool
  default     = false
}

variable "extra_api_secrets" {
  description = "Secrets to mount on api once they have a value: TICKET_SIGNING_KEY, SUPABASE_URL, SUPABASE_ANON_KEY, SUPABASE_SERVICE_ROLE_KEY, PUSH_NOTIFICATION_TOKEN."
  type        = list(string)
  default     = []
}

variable "live_max_instances" {
  description = "TODO-CONFIRM (D8): max live instances (also the cost guard, D7)."
  type        = number
  default     = 2
}

locals {
  compute_labels = { app = "tagwuid", env = local.env }

  # Direct VPC egress for api and worker only (Cloud SQL private IP, Redis).
  vpc_egress = {
    network    = module.network.network_name
    subnetwork = module.network.subnet_name
    egress     = "PRIVATE_RANGES_ONLY"
  }

  # Plain runtime configuration shared by api and worker (names TODO-CONFIRM in H11).
  backend_env = {
    REDIS_HOST                = module.redis.host
    REDIS_PORT                = tostring(module.redis.port)
    DB_NAME                   = module.cloud_sql.db_name
    CLOUD_SQL_CONNECTION_NAME = module.cloud_sql.connection_name
    R2_PRIVATE_BUCKET         = module.r2.private_bucket_name
    R2_PUBLIC_BUCKET          = module.r2.public_bucket_name
    CDN_URL                   = module.cdn.public_url
  }

  # Secret env vars: name = Secret Manager name (rule 6.2).
  worker_secret_names = ["DATABASE_URL", "REDIS_AUTH", "REDIS_CA", "R2_ENDPOINT", "R2_ACCESS_KEY_ID", "R2_SECRET_ACCESS_KEY"]
  api_secret_names    = concat(local.worker_secret_names, var.extra_api_secrets)
  worker_secret_env = { for n in local.worker_secret_names : n => { secret = module.secrets.secret_ids[n], version = "latest" } }
  api_secret_env    = { for n in local.api_secret_names : n => { secret = module.secrets.secret_ids[n], version = "latest" } }
}

# H5: GPU, IAM-only (ingress all + IAM, plan table), no VPC/SQL/secrets, only sa-worker invokes.
module "ml" {
  source     = "../../modules/compute/cloud-run-service"
  depends_on = [
    module.project_services,
    module.service_accounts,
  ]

  project_id            = var.project_id
  location              = var.region
  name                  = "ml"
  labels                = merge(local.compute_labels, { component = "ml" })
  deletion_protection   = false
  image                 = var.service_images["ml"]
  container_port        = var.container_ports["ml"]
  service_account_email = module.service_accounts.ml_email
  ingress               = "INGRESS_TRAFFIC_ALL"
  invoker_members       = { worker = "serviceAccount:${module.service_accounts.worker_email}" }

  cpu      = "4"
  memory   = "16Gi"
  cpu_idle = false
  gpu = var.ml_gpu_enabled ? {
    type                      = "nvidia-l4" # H1 confirmed L4 in europe-west1 (closed #30)
    count                     = 1
    zonal_redundancy_disabled = true # design assumes off (H1)
  } : null
  min_instances   = 0
  max_instances   = 1   # D7 cost guard
  concurrency     = 1   # TODO-CONFIRM (H10/D10)
  timeout_seconds = 480 # D10 example: ml < worker < dispatch deadline
  startup_probe   = { type = "http", path = var.health_paths["ml"], port = var.container_ports["ml"] }
}

# H4: same backend image, private (internal ingress + IAM), Cloud SQL + Redis via VPC.
module "worker" {
  source     = "../../modules/compute/cloud-run-service"
  depends_on = [
    module.project_services,
    module.network,
    module.service_accounts,
    module.secrets,
    module.cloud_sql,
    module.redis,
    module.r2,
    google_secret_manager_secret_version.database_url,
    google_secret_manager_secret_version.redis_ca,
    google_secret_manager_secret_version.r2_endpoint,
    module.cdn,
    module.ml,
  ]

  project_id            = var.project_id
  location              = var.region
  name                  = "worker"
  labels                = merge(local.compute_labels, { component = "worker" })
  deletion_protection   = false
  image                 = var.service_images["worker"]
  container_port        = var.container_ports["worker"]
  service_account_email = module.service_accounts.worker_email
  ingress               = "INGRESS_TRAFFIC_INTERNAL_ONLY"
  invoker_members       = { task_invoker = "serviceAccount:${module.service_accounts.task_invoker_email}" }

  cpu                 = "1"     # TODO-CONFIRM (H4)
  memory              = "512Mi" # TODO-CONFIRM (H4)
  min_instances       = 0
  max_instances       = 3   # D7 cost guard
  concurrency         = 1   # TODO-CONFIRM (H4/D10)
  timeout_seconds     = 540 # D10 example
  vpc_access          = local.vpc_egress
  cloud_sql_instances = [module.cloud_sql.connection_name]
  secret_env_vars     = local.worker_secret_env
  env_vars = merge(local.backend_env, {
    ML_URL = module.ml.uri # TODO-CONFIRM name (H11)
  })
}

# H6: public WebSocket, no VPC/SQL/secrets, sa-live (no roles), public key only.
module "live" {
  source     = "../../modules/compute/cloud-run-service"
  depends_on = [
    module.project_services,
    module.service_accounts,
  ]

  project_id            = var.project_id
  location              = var.region
  name                  = "live"
  labels                = merge(local.compute_labels, { component = "live" })
  deletion_protection   = false
  image                 = var.service_images["live"]
  container_port        = var.container_ports["live"]
  service_account_email = module.service_accounts.live_email
  ingress               = "INGRESS_TRAFFIC_ALL"
  allow_unauthenticated = true # on purpose: protected by the signed ticket (rule 10)

  cpu             = "1"     # TODO-CONFIRM (D8)
  memory          = "512Mi" # TODO-CONFIRM (D8)
  min_instances   = 0       # dev: scale to zero; prod: 1
  max_instances   = var.live_max_instances
  concurrency     = var.live_concurrency
  timeout_seconds = 3600 # WebSocket session = one long request (Cloud Run max)
  env_vars = {
    TICKET_PUBLIC_KEY = var.ticket_public_key
  }
}

# H3: public API, Cloud SQL + Redis via VPC, all api secrets, URLs of worker and live.
module "api" {
  source     = "../../modules/compute/cloud-run-service"
  depends_on = [
    module.project_services,
    module.network,
    module.service_accounts,
    module.secrets,
    module.cloud_sql,
    module.redis,
    module.r2,
    google_secret_manager_secret_version.database_url,
    google_secret_manager_secret_version.redis_ca,
    google_secret_manager_secret_version.r2_endpoint,
    module.cdn,
    module.cloud_tasks,
    module.worker,
    module.live,
  ]

  project_id            = var.project_id
  location              = var.region
  name                  = "api"
  labels                = merge(local.compute_labels, { component = "api" })
  deletion_protection   = false
  image                 = var.service_images["api"]
  container_port        = var.container_ports["api"]
  service_account_email = module.service_accounts.api_email
  ingress               = "INGRESS_TRAFFIC_ALL"
  allow_unauthenticated = true # token checked in code (plan table)

  cpu                 = "1"     # TODO-CONFIRM (H3)
  memory              = "512Mi" # TODO-CONFIRM (H3)
  min_instances       = 0
  max_instances       = 3    # TODO-CONFIRM (H3)
  concurrency         = 80   # TODO-CONFIRM (H3)
  timeout_seconds     = 3600 # result WebSocket (D12); TODO-CONFIRM (H3)
  vpc_access          = local.vpc_egress
  cloud_sql_instances = [module.cloud_sql.connection_name]
  secret_env_vars     = local.api_secret_env
  env_vars = merge(local.backend_env, {
    WORKER_URL      = module.worker.uri
    LIVE_URL        = module.live.uri
    TASK_INVOKER_SA = module.service_accounts.task_invoker_email # TODO-CONFIRM name (H11)
    QUEUE_ID        = module.cloud_tasks.queue_id # TODO-CONFIRM name (H11)
  })
}

output "service_urls" {
  description = "Cloud Run URLs per service."
  value = {
    api    = module.api.uri
    worker = module.worker.uri
    ml     = module.ml.uri
    live   = module.live.uri
  }
}
