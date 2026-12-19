variable "project_id" {
  description = "Google Cloud project hosting the VPC."
  type        = string
}

variable "network_name" {
  description = "VPC network name."
  type        = string
}

variable "subnet_name" {
  description = "Regional subnet name."
  type        = string
}

variable "region" {
  description = "Region for the subnet."
  type        = string
}

variable "subnet_cidr" {
  description = "Primary IPv4 range for the regional subnet; must not overlap existing connected networks."
  type        = string
}

variable "private_services_range_name" {
  description = "Name of the allocated range used for Private Service Access."
  type        = string
}

variable "private_services_prefix_length" {
  description = "Prefix length of the reserved private services access range, shared by Cloud SQL and Memorystore. 20 or smaller is recommended; cannot shrink later."
  type        = number
  default     = 20

  validation {
    condition     = var.private_services_prefix_length >= 16 && var.private_services_prefix_length <= 24
    error_message = "private_services_prefix_length must be between 16 and 24."
  }
}
