variable "project_id" {
  description = "Google Cloud project where the Tagwuid service accounts are created."
  type        = string

  validation {
    condition     = can(regex("^tagwuid-(dev|prod)$", var.project_id))
    error_message = "project_id must follow tagwuid-<env>."
  }
}
