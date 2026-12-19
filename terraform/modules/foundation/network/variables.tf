variable "project_id" {
  description = "GCP project hosting the VPC."
  type        = string

  validation {
    condition     = can(regex("^tagwuid-(dev|prod)$", var.project_id))
    error_message = "project_id must follow tagwuid-<env>."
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

variable "network_name" {
  description = "Custom-mode VPC network name."
  type        = string

  validation {
    condition     = var.network_name != ""
    error_message = "network_name must not be empty."
  }
}

variable "subnet_name" {
  description = "Regional subnet name."
  type        = string

  validation {
    condition     = var.subnet_name != ""
    error_message = "subnet_name must not be empty."
  }
}

variable "region" {
  description = "Region for the subnet."
  type        = string
  default     = "europe-west1"

  validation {
    condition     = var.region == "europe-west1"
    error_message = "The Tagwuid plan requires europe-west1."
  }
}

variable "subnet_cidr" {
  description = "Primary IPv4 range for the regional subnet; /24 is sufficient for dev API and Worker Direct VPC scaling limits."
  type        = string
  default     = "10.10.0.0/24"

  validation {
    condition     = can(cidrnetmask(var.subnet_cidr))
    error_message = "subnet_cidr must be a valid IPv4 CIDR."
  }
}

variable "private_services_range_name" {
  description = "Name of the allocated range used for Private Service Access."
  type        = string
}

variable "private_services_prefix_length" {
  description = "Prefix length of the reserved private services access range, shared by Cloud SQL and Memorystore."
  type        = number
  default     = 24

  validation {
    condition     = var.private_services_prefix_length >= 16 && var.private_services_prefix_length <= 24
    error_message = "private_services_prefix_length must be between 16 and 24."
  }
}
