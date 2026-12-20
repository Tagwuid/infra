locals {
  labels = merge(var.labels, { managed_by = "terraform" })

  resource_limits = merge(
    {
      cpu    = var.cpu
      memory = var.memory
    },
    var.gpu == null ? {} : { "nvidia.com/gpu" = tostring(var.gpu.count) }
  )

  cloud_sql_volume_name = "cloudsql"
}

resource "google_cloud_run_v2_service" "this" {
  project             = var.project_id
  name                = var.name
  location            = var.location
  description         = var.description
  ingress             = var.ingress
  deletion_protection = var.deletion_protection
  labels              = local.labels

  template {
    service_account                  = var.service_account_email
    timeout                          = "${var.timeout_seconds}s"
    max_instance_request_concurrency = var.concurrency
    execution_environment            = var.execution_environment
    gpu_zonal_redundancy_disabled    = var.gpu == null ? null : var.gpu.zonal_redundancy_disabled

    scaling {
      min_instance_count = var.min_instances
      max_instance_count = var.max_instances
    }

    dynamic "node_selector" {
      for_each = var.gpu == null ? [] : [var.gpu]
      content {
        accelerator = node_selector.value.type
      }
    }

    dynamic "vpc_access" {
      for_each = var.vpc_access == null ? [] : [var.vpc_access]
      content {
        egress = vpc_access.value.egress
        network_interfaces {
          network    = vpc_access.value.network
          subnetwork = vpc_access.value.subnetwork
          tags       = vpc_access.value.tags
        }
      }
    }

    dynamic "volumes" {
      for_each = length(var.cloud_sql_instances) > 0 ? [1] : []
      content {
        name = local.cloud_sql_volume_name
        cloud_sql_instance {
          instances = var.cloud_sql_instances
        }
      }
    }

    containers {
      image   = var.image
      command = var.command
      args    = var.args

      ports {
        container_port = var.container_port
      }

      resources {
        limits            = local.resource_limits
        cpu_idle          = var.cpu_idle
        startup_cpu_boost = var.startup_cpu_boost
      }

      dynamic "env" {
        for_each = var.env_vars
        content {
          name  = env.key
          value = env.value
        }
      }

      dynamic "env" {
        for_each = var.secret_env_vars
        content {
          name = env.key
          value_source {
            secret_key_ref {
              secret  = env.value.secret
              version = env.value.version
            }
          }
        }
      }

      dynamic "volume_mounts" {
        for_each = length(var.cloud_sql_instances) > 0 ? [1] : []
        content {
          name       = local.cloud_sql_volume_name
          mount_path = "/cloudsql"
        }
      }

      dynamic "startup_probe" {
        for_each = var.startup_probe == null ? [] : [var.startup_probe]
        content {
          initial_delay_seconds = startup_probe.value.initial_delay_seconds
          period_seconds        = startup_probe.value.period_seconds
          timeout_seconds       = startup_probe.value.timeout_seconds
          failure_threshold     = startup_probe.value.failure_threshold

          dynamic "http_get" {
            for_each = startup_probe.value.type == "http" ? [1] : []
            content {
              path = startup_probe.value.path
              port = startup_probe.value.port
            }
          }

          dynamic "tcp_socket" {
            for_each = startup_probe.value.type == "tcp" ? [1] : []
            content {
              port = startup_probe.value.port
            }
          }
        }
      }
    }
  }

  traffic {
    type    = "TRAFFIC_TARGET_ALLOCATION_TYPE_LATEST"
    percent = 100
  }

  lifecycle {
    ignore_changes = [client, client_version, template[0].containers[0].image]
    precondition {
      condition     = var.gpu == null || !var.cpu_idle
      error_message = "Cloud Run GPU requires instance-based billing: set cpu_idle = false."
    }
    precondition {
      condition     = var.gpu == null || var.startup_probe != null
      error_message = "GPU services must define a startup_probe that passes only after the model is loaded."
    }
    precondition {
      condition     = var.min_instances <= var.max_instances
      error_message = "min_instances must be <= max_instances."
    }
  }
}

# Public access 
resource "google_cloud_run_v2_service_iam_member" "public" {
  count = var.allow_unauthenticated ? 1 : 0

  project  = google_cloud_run_v2_service.this.project
  location = google_cloud_run_v2_service.this.location
  name     = google_cloud_run_v2_service.this.name
  role     = "roles/run.invoker"
  member   = "allUsers"
}

# Authenticated callers (e.g. task-invoker SA -> Worker, Worker SA -> ML).
# Additive (iam_member), so it never removes bindings owned by someone else.
resource "google_cloud_run_v2_service_iam_member" "invokers" {
  for_each = var.invoker_members

  project  = google_cloud_run_v2_service.this.project
  location = google_cloud_run_v2_service.this.location
  name     = google_cloud_run_v2_service.this.name
  role     = "roles/run.invoker"
  member   = each.value
}
