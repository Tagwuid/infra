
# ---------------------------------------------------------------- identity ---

variable "project_id" {
  description = "GCP project that owns the service."
  type        = string
}

variable "name" {
  description = "Cloud Run service name (lowercase letters, digits, hyphens; max 49 chars)."
  type        = string

  validation {
    condition     = can(regex("^[a-z]([-a-z0-9]{0,47}[a-z0-9])?$", var.name))
    error_message = "name must start with a letter, contain only a-z, 0-9 and '-', not end with '-', and be at most 49 characters."
  }
}

variable "location" {
  description = "Region. All Tajweed services share one region (docs: europe-west1 is an unconfirmed working assumption)."
  type        = string
}

variable "description" {
  description = "Human-readable description of the service."
  type        = string
  default     = null
}

variable "labels" {
  description = "Labels for the service. Must include app, env and component (team naming rules, section 6.2). managed_by = \"terraform\" is always added."
  type        = map(string)

  validation {
    condition     = alltrue([for k in ["app", "env", "component"] : contains(keys(var.labels), k)])
    error_message = "labels must include the keys app, env and component."
  }
}

variable "deletion_protection" {
  description = "Block terraform destroy of this service. Default true (provider default); dev may set false."
  type        = bool
  default     = true
}

# ---------------------------------------------------------------- container ---

variable "image" {
  description = "Full immutable image reference supplied by the application owner (e.g. REGION-docker.pkg.dev/PROJECT/REPO/IMAGE@sha256:... or :tag)."
  type        = string
  nullable    = false

  validation {
    condition     = length(trimspace(var.image)) > 0
    error_message = "image must be a non-empty image reference."
  }
}

variable "container_port" {
  description = "Port the container listens on. Application contract, not in the design docs, so no default."
  type        = number
  nullable    = false

  validation {
    condition     = var.container_port >= 1 && var.container_port <= 65535
    error_message = "container_port must be between 1 and 65535."
  }
}

variable "command" {
  description = "Override the image ENTRYPOINT. null = use the image's own (startup commands are an application responsibility)."
  type        = list(string)
  default     = null
}

variable "args" {
  description = "Override the image CMD. null = use the image's own."
  type        = list(string)
  default     = null
}

variable "env_vars" {
  description = "Plain environment variables. NEVER put secrets here; use secret_env_vars."
  type        = map(string)
  default     = {}
}

variable "secret_env_vars" {
  description = "Environment variables sourced from Secret Manager: name => { secret = SECRET_ID, version = \"latest\" or a number }. The service account needs roles/secretmanager.secretAccessor on each secret (granted outside this module)."
  type = map(object({
    secret  = string
    version = string
  }))
  default = {}
}

# ---------------------------------------------------------------- compute ---

variable "cpu" {
  description = "CPU limit, e.g. \"1\" or \"4\". No default: documented per service."
  type        = string
  nullable    = false
}

variable "memory" {
  description = "Memory limit, e.g. \"512Mi\", \"1Gi\", \"16Gi\". No default: documented per service."
  type        = string
  nullable    = false
}

variable "cpu_idle" {
  description = "true = request-based billing (CPU only while handling requests); false = instance-based billing (CPU always allocated). Default true is Cloud Run's own default. GPU services must set false."
  type        = bool
  default     = true
}

variable "startup_cpu_boost" {
  description = "Extra CPU during container start. Off by default; enable only if cold-start measurements justify it."
  type        = bool
  default     = false
}

variable "gpu" {
  description = "GPU settings, or null for no GPU. Cloud Run GPU requires instance-based billing (cpu_idle = false), a startup probe, and at least 4 vCPU / 16 GiB for NVIDIA L4."
  type = object({
    type                      = string
    count                     = number
    zonal_redundancy_disabled = bool
  })
  default = null

  validation {
    condition     = var.gpu == null || try(var.gpu.count >= 1, false)
    error_message = "gpu.count must be at least 1."
  }
}

# ---------------------------------------------------------------- scaling ---

variable "min_instances" {
  description = "Minimum instances (0 = scale to zero)."
  type        = number
  nullable    = false

  validation {
    condition     = var.min_instances >= 0
    error_message = "min_instances must be >= 0."
  }
}

variable "max_instances" {
  description = "Maximum instances. Required on purpose: it caps cost and protects PostgreSQL / GPU quota."
  type        = number
  nullable    = false

  validation {
    condition     = var.max_instances >= 1
    error_message = "max_instances must be >= 1."
  }
}

variable "concurrency" {
  description = "Max concurrent requests (and WebSocket connections) per instance."
  type        = number
  nullable    = false

  validation {
    condition     = var.concurrency >= 1 && var.concurrency <= 1000
    error_message = "concurrency must be between 1 and 1000."
  }
}

variable "timeout_seconds" {
  description = "Request timeout in seconds (Cloud Run maximum is 3600)."
  type        = number
  nullable    = false

  validation {
    condition     = var.timeout_seconds >= 1 && var.timeout_seconds <= 3600
    error_message = "timeout_seconds must be between 1 and 3600."
  }
}

variable "execution_environment" {
  description = "EXECUTION_ENVIRONMENT_GEN1 or EXECUTION_ENVIRONMENT_GEN2. null = platform default."
  type        = string
  default     = null

  validation {
    condition     = var.execution_environment == null || contains(["EXECUTION_ENVIRONMENT_GEN1", "EXECUTION_ENVIRONMENT_GEN2"], coalesce(var.execution_environment, "x"))
    error_message = "execution_environment must be null, EXECUTION_ENVIRONMENT_GEN1 or EXECUTION_ENVIRONMENT_GEN2."
  }
}

# ---------------------------------------------------------------- health ---

variable "startup_probe" {
  description = "Startup probe. type is \"http\" or \"tcp\". Unset numeric fields use Cloud Run defaults. Required when gpu is set (probe must pass only after the model is loaded). Path/port are application contract."
  type = object({
    type                  = string
    path                  = optional(string)
    port                  = optional(number)
    initial_delay_seconds = optional(number)
    period_seconds        = optional(number)
    timeout_seconds       = optional(number)
    failure_threshold     = optional(number)
  })
  default = null

  validation {
    condition     = var.startup_probe == null || contains(["http", "tcp"], try(var.startup_probe.type, ""))
    error_message = "startup_probe.type must be \"http\" or \"tcp\"."
  }

  validation {
    condition     = var.startup_probe == null || try(var.startup_probe.type, "") != "tcp" || try(var.startup_probe.port, null) != null
    error_message = "startup_probe.port is required when startup_probe.type is \"tcp\"."
  }
}

# ---------------------------------------------------------------- network ---

variable "ingress" {
  description = "INGRESS_TRAFFIC_ALL, INGRESS_TRAFFIC_INTERNAL_ONLY or INGRESS_TRAFFIC_INTERNAL_LOAD_BALANCER. No default: a security decision."
  type        = string
  nullable    = false

  validation {
    condition     = contains(["INGRESS_TRAFFIC_ALL", "INGRESS_TRAFFIC_INTERNAL_ONLY", "INGRESS_TRAFFIC_INTERNAL_LOAD_BALANCER"], var.ingress)
    error_message = "ingress must be INGRESS_TRAFFIC_ALL, INGRESS_TRAFFIC_INTERNAL_ONLY or INGRESS_TRAFFIC_INTERNAL_LOAD_BALANCER."
  }
}

variable "vpc_access" {
  description = "Direct VPC egress (no Serverless VPC Access connector). null = no VPC. egress: ALL_TRAFFIC or PRIVATE_RANGES_ONLY. Network/subnet come from the networking owner."
  type = object({
    network    = string
    subnetwork = string
    tags       = optional(list(string), [])
    egress     = string
  })
  default = null

  validation {
    condition     = var.vpc_access == null || contains(["ALL_TRAFFIC", "PRIVATE_RANGES_ONLY"], try(var.vpc_access.egress, ""))
    error_message = "vpc_access.egress must be ALL_TRAFFIC or PRIVATE_RANGES_ONLY."
  }
}

variable "cloud_sql_instances" {
  description = "Cloud SQL connection names (PROJECT:REGION:INSTANCE) to mount at /cloudsql. The service account needs roles/cloudsql.client (granted outside this module)."
  type        = list(string)
  default     = []
}

# ---------------------------------------------------------------- identity & access ---

variable "service_account_email" {
  description = "Runtime service account (created and granted roles outside this module). Required: never fall back to the default compute service account."
  type        = string
  nullable    = false

  validation {
    condition     = can(regex("@.+\\.iam\\.gserviceaccount\\.com$", var.service_account_email))
    error_message = "service_account_email must look like NAME@PROJECT.iam.gserviceaccount.com."
  }
}

variable "allow_unauthenticated" {
  description = "Grant roles/run.invoker to allUsers (public endpoint). Default false. Needs an org policy that allows allUsers."
  type        = bool
  default     = false
}

variable "invoker_members" {
  description = "IAM members granted roles/run.invoker, as a map of STATIC key => member, e.g. { task_invoker = \"serviceAccount:$${module.service_accounts.task_invoker_email}\" }. Keys must be known at plan time; values may come from other modules created in the same apply."
  type        = map(string)
  default     = {}
}
