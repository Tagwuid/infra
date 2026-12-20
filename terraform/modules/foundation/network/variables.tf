variable "project_id" {
  description = "GCP project hosting the VPC (tagwuid-<env>, optional D2 suffix)."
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

variable "network_name" {
  description = "Custom-mode VPC network name."
  type        = string

  validation {
    condition     = can(regex("^[a-z]([-a-z0-9]{0,61}[a-z0-9])?$", var.network_name))
    error_message = "network_name must be a valid GCP resource name (lowercase, digits, hyphens, max 63)."
  }
}

variable "subnet_name" {
  description = "Regional subnet name."
  type        = string

  validation {
    condition     = can(regex("^[a-z]([-a-z0-9]{0,61}[a-z0-9])?$", var.subnet_name))
    error_message = "subnet_name must be a valid GCP resource name (lowercase, digits, hyphens, max 63)."
  }
}

variable "region" {
  description = "Subnet region: europe-west1 (D1) or the documented fallback europe-west4."
  type        = string
  default     = "europe-west1"

  validation {
    condition     = contains(["europe-west1", "europe-west4"], var.region)
    error_message = "region must be europe-west1 (D1) or the fallback europe-west4."
  }
}

variable "subnet_cidr" {
  description = "Primary IPv4 range of the subnet used by Cloud Run Direct VPC egress (api, worker) and the migration job. Each instance uses addresses: plan for about 2 x the sum of max_instances. /24 suits dev."
  type        = string
  default     = "10.10.0.0/24"

  validation {
    condition     = try(cidrsubnet(var.subnet_cidr, 0, 0) == var.subnet_cidr, false)
    error_message = "subnet_cidr must be a valid IPv4 network address in CIDR form, e.g. 10.10.0.0/24."
  }

  validation {
    condition = try(anytrue([
      for private in ["10.0.0.0/8", "172.16.0.0/12", "192.168.0.0/16"] :
      tonumber(split("/", var.subnet_cidr)[1]) >= tonumber(split("/", private)[1]) &&
      cidrsubnet("${split("/", var.subnet_cidr)[0]}/${split("/", private)[1]}", 0, 0) == private
    ]), false)
    error_message = "subnet_cidr must be inside an RFC 1918 private range (10/8, 172.16/12, 192.168/16)."
  }

  validation {
    condition     = try(tonumber(split("/", var.subnet_cidr)[1]) >= 20 && tonumber(split("/", var.subnet_cidr)[1]) <= 26, false)
    error_message = "subnet_cidr prefix must be between /20 and /26 (Direct VPC egress needs room; /26 is the smallest sensible size)."
  }
}

variable "private_services_range_name" {
  description = "Name of the first /24 range reserved for private service access (Cloud SQL, Memorystore)."
  type        = string

  validation {
    condition     = can(regex("^[a-z]([-a-z0-9]{0,61}[a-z0-9])?$", var.private_services_range_name))
    error_message = "private_services_range_name must be a valid GCP resource name."
  }
}

variable "private_services_prefix_length" {
  description = "Prefix length of the second reserved range for private service access. Google recommends /20 or larger; a range cannot shrink later."
  type        = number
  default     = 20

  validation {
    condition     = var.private_services_prefix_length >= 16 && var.private_services_prefix_length <= 24
    error_message = "private_services_prefix_length must be between 16 and 24."
  }
}
