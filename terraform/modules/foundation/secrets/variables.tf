variable "project_id" {
  description = "GCP project for the secrets (tagwuid-<env>, optional D2 suffix)."
  type        = string

  validation {
    condition     = can(regex("^tagwuid-(dev|prod)(-[a-z0-9]+)?$", var.project_id)) && length(var.project_id) <= 30
    error_message = "project_id must be tagwuid-dev or tagwuid-prod, optionally followed by -<suffix>."
  }
}

variable "env" {
  description = "Environment label value."
  type        = string
  default     = "dev"

  validation {
    condition     = contains(["dev", "prod"], var.env)
    error_message = "env must be dev or prod."
  }
}

variable "replica_locations" {
  description = "Regions that store secret payloads. One region only (D1)."
  type        = list(string)
  default     = ["europe-west1"]

  validation {
    condition     = length(var.replica_locations) > 0 && alltrue([for l in var.replica_locations : contains(["europe-west1", "europe-west4"], l)])
    error_message = "replica_locations must be europe-west1 (D1) or the fallback europe-west4."
  }
}

variable "accessor_emails" {
  description = "Runtime service accounts that may read secrets: exactly api and worker. ml and live get no secret access (D9, rule 10), so they cannot be listed."
  type        = map(string)

  validation {
    condition     = toset(keys(var.accessor_emails)) == toset(["api", "worker"])
    error_message = "accessor_emails must have exactly the keys api and worker."
  }
}

variable "secrets" {
  description = "Secret name (UPPER_SNAKE_CASE, same as the env var that uses it, rule 6.2) => description and readers (api and/or worker). Names marked TODO-CONFIRM need the backend team's confirmation."
  type = map(object({
    description = string
    accessors   = list(string)
  }))
  default = {
    DATABASE_URL = {
      description = "PostgreSQL connection URL for the app user (plan Z8, rule 6.2)."
      accessors   = ["api", "worker"]
    }
    DB_USERNAME = {
      description = "TODO-CONFIRM: Cloud SQL app user name (used by the manual user creation in the cloud-sql README); drop if the backend only reads DATABASE_URL."
      accessors   = ["api", "worker"]
    }
    DB_PASSWORD = {
      description = "TODO-CONFIRM: Cloud SQL app user password (see DB_USERNAME)."
      accessors   = ["api", "worker"]
    }
    REDIS_AUTH = {
      description = "Memorystore AUTH string. Version written by the redis module (A3)."
      accessors   = ["api", "worker"]
    }
    REDIS_CA = {
      description = "TODO-CONFIRM name: Memorystore server CA certificate for TLS (A3 must add the version)."
      accessors   = ["api", "worker"]
    }
    R2_ACCESS_KEY_ID = {
      description = "R2 S3 access key ID, scoped to the Tagwuid buckets (A4)."
      accessors   = ["api", "worker"]
    }
    R2_SECRET_ACCESS_KEY = {
      description = "R2 S3 secret access key, scoped to the Tagwuid buckets (A4)."
      accessors   = ["api", "worker"]
    }
    R2_ENDPOINT = {
      description = "R2 S3 endpoint. Contains the Cloudflare account ID. Written by environments/dev."
      accessors   = ["api", "worker"]
    }
    TICKET_SIGNING_KEY = {
      description = "Private key that signs live session tickets. Only api may read it; live gets the public key as plain config."
      accessors   = ["api"]
    }
    SUPABASE_URL = {
      description = "TODO-CONFIRM name: Supabase project URL (D3)."
      accessors   = ["api"]
    }
    SUPABASE_ANON_KEY = {
      description = "TODO-CONFIRM name and need: Supabase anon key (D3)."
      accessors   = ["api"]
    }
    SUPABASE_SERVICE_ROLE_KEY = {
      description = "TODO-CONFIRM name and need: Supabase service-role key (D3)."
      accessors   = ["api"]
    }
    PUSH_NOTIFICATION_TOKEN = {
      description = "TODO-CONFIRM name and reader (api or worker): push notification credential (D12)."
      accessors   = ["api"]
    }
  }

  validation {
    condition     = alltrue([for name in keys(var.secrets) : can(regex("^[A-Z][A-Z0-9_]*$", name))])
    error_message = "Secret names must be UPPER_SNAKE_CASE (rule 6.2)."
  }

  validation {
    condition     = alltrue(flatten([for cfg in values(var.secrets) : [for a in cfg.accessors : contains(["api", "worker"], a)]]))
    error_message = "Accessors can only be api or worker. ml and live never read secrets."
  }

  validation {
    condition     = !contains(keys(var.secrets), "TICKET_SIGNING_KEY") || try(var.secrets["TICKET_SIGNING_KEY"].accessors == tolist(["api"]), false)
    error_message = "TICKET_SIGNING_KEY must be readable by api only."
  }

  validation {
    condition     = alltrue([for required in ["DATABASE_URL", "REDIS_AUTH", "TICKET_SIGNING_KEY", "R2_ACCESS_KEY_ID", "R2_SECRET_ACCESS_KEY"] : contains(keys(var.secrets), required)])
    error_message = "DATABASE_URL, REDIS_AUTH, TICKET_SIGNING_KEY and the R2 keys are required by the plan."
  }
}
