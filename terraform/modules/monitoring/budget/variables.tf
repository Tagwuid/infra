variable "billing_account_id" {
  description = "Billing account that owns the budget."
  type        = string

  validation {
    condition     = length(trimspace(var.billing_account_id)) > 0
    error_message = "billing_account_id must not be empty."
  }
}

variable "project_number" {
  description = "Numeric project number to include in the budget."
  type        = string

  validation {
    condition     = can(regex("^[0-9]+$", var.project_number))
    error_message = "project_number must contain only digits."
  }
}

variable "monthly_budget_amount" {
  description = "Monthly budget in the billing account's currency."
  type = object({
    units = string
    nanos = number
  })

  validation {
    condition = can(tonumber(var.monthly_budget_amount.units)) && (
      tonumber(var.monthly_budget_amount.units) >= 0 &&
      floor(tonumber(var.monthly_budget_amount.units)) == tonumber(var.monthly_budget_amount.units) &&
      var.monthly_budget_amount.nanos >= 0 &&
      floor(var.monthly_budget_amount.nanos) == var.monthly_budget_amount.nanos &&
      var.monthly_budget_amount.nanos < 1000000000 &&
      (tonumber(var.monthly_budget_amount.units) > 0 || var.monthly_budget_amount.nanos > 0)
    )
    error_message = "monthly_budget_amount must be positive, with nanos between 0 and 999999999."
  }
}

variable "display_name" {
  description = "Name shown for the budget in Cloud Billing."
  type        = string
  default     = "Tagwuid monthly budget"

  validation {
    condition     = length(trimspace(var.display_name)) > 0 && length(var.display_name) <= 60
    error_message = "display_name must be non-empty and no longer than 60 characters."
  }
}

variable "threshold_percentages" {
  description = "Fractions of the monthly budget that trigger alerts (for example, 0.9 is 90%)."
  type        = set(number)
  default     = [0.5, 0.9, 1.0]

  validation {
    condition     = length(var.threshold_percentages) > 0 && alltrue([for threshold in var.threshold_percentages : threshold > 0])
    error_message = "threshold_percentages must contain at least one positive value."
  }
}

variable "monitoring_notification_channels" {
  description = "Full Cloud Monitoring notification channel resource names for budget alerts."
  type        = list(string)
  default     = []

  validation {
    condition     = length(var.monitoring_notification_channels) <= 5 && alltrue([for channel in var.monitoring_notification_channels : length(trimspace(channel)) > 0])
    error_message = "Provide at most five non-empty notification channel names."
  }
}

variable "disable_default_iam_recipients" {
  description = "Whether to suppress notifications to billing account administrators and users."
  type        = bool
  default     = false
}
