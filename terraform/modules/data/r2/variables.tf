variable "account_id" {
  description = "Cloudflare account ID."
  type        = string
}

variable "private_bucket_name" {
  description = "Name of the private R2 bucket (student recordings)."
  type        = string
}

variable "public_bucket_name" {
  description = "Name of the public R2 bucket."
  type        = string
}

variable "jurisdiction" {
  description = "R2 jurisdiction of the buckets: default, eu or fedramp. Cannot be changed after creation."
  type        = string
  default     = "default"

  validation {
    condition     = contains(["default", "eu", "fedramp"], var.jurisdiction)
    error_message = "jurisdiction must be default, eu, or fedramp."
  }
}

variable "location" {
  description = "R2 location hint (e.g. weur, eeur, enam). Cannot be changed after creation."
  type        = string
  default     = "weur"
}

variable "storage_class" {
  description = "Standard or InfrequentAccess."
  type        = string
  default     = "Standard"
}

variable "private_lifecycle_enabled" {
  description = "Create the auto-delete lifecycle for the private bucket."
  type        = bool
  default     = false
}

variable "private_retention_days" {
  description = "Days before private objects are deleted."
  type        = number
  default     = 30
}

variable "public_lifecycle_enabled" {
  description = "Create the auto-delete lifecycle for the public bucket. Keep false if it holds permanent files."
  type        = bool
  default     = false
}

variable "public_retention_days" {
  description = "Days before public objects are deleted (only if public_lifecycle_enabled)."
  type        = number
  default     = 365
}

variable "private_bucket_delete_private_objects_after_retention_enabled" {
  description = "Whether the private bucket's delete-private-objects-after-retention rule is active."
  type        = bool
  default     = true
}

variable "public_bucket_delete_public_objects_after_retention_enabled" {
  description = "Whether the public bucket's delete-public-objects-after-retention rule is active."
  type        = bool
  default     = true
}