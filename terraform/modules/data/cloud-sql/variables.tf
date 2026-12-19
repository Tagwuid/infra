variable "name" {
  description = "The name of the Cloud SQL instance."
  type        = string
}
variable "region" {
  description = "The region where the Cloud SQL instance will be created."
  type        = string
}
variable "network_id" {
  description = "The ID of the network to which the Cloud SQL instance will be attached."
  type        = string
}
variable "tier" {
  description = "The tier of the Cloud SQL instance."
  type        = string
}
variable "disk_size_gb" {
  description = "The size of the disk for the Cloud SQL instance."
  type        = number
  default     = 10
}
variable "high_availability" {
  description = "Whether to enable high availability for the Cloud SQL instance."
  type        = bool
  default     = false
}
variable "deletion_protection" {
  description = "Whether to enable deletion protection for the Cloud SQL instance."
  type        = bool
  default     = true
}
variable "db_name" {
  description = "The non-sensitive name of the database."
  type        = string
}