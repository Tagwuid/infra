variable "project_id" {
  description = "The Google Cloud project."
  type        = string
}

variable "name" {
  description = "Redis instance name."
  type        = string
}

variable "region" {
  description = "Region of the Redis instance."
  type        = string
}

variable "network_id" {
  description = "Full ID of the VPC network (from the network module)."
  type        = string
}

variable "auth_secret_id" {
  description = "Full resource ID of the Secret Manager secret that holds the Redis AUTH string (from the secrets module)."
  type        = string
}

variable "tier" {
  description = "BASIC or STANDARD_HA."
  type        = string
  default     = "BASIC"
}

variable "memory_size_gb" {
  description = "Redis memory size in GB."
  type        = number
  default     = 1
}

variable "redis_version" {
  description = "Redis version."
  type        = string
  default     = "REDIS_7_0"
}

variable "connect_mode" {
  description = "DIRECT_PEERING or PRIVATE_SERVICE_ACCESS. The latter needs private service access in the network module."
  type        = string
  default     = "PRIVATE_SERVICE_ACCESS"
}

variable "deletion_protection" {
  description = "Prevent accidental deletion (set true in prod)."
  type        = bool
  default     = false
}

variable "labels" {
  description = "Labels for cost tracking."
  type        = map(string)
  default     = {}
}