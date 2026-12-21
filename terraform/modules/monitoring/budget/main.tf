resource "google_billing_budget" "this" {
  billing_account = var.billing_account_id
  display_name    = var.display_name

  budget_filter {
    projects        = ["projects/${var.project_number}"]
    calendar_period = "MONTH"
  }

  amount {
    specified_amount {
      units = var.monthly_budget_amount.units
      nanos = var.monthly_budget_amount.nanos
    }
  }

  dynamic "threshold_rules" {
    for_each = var.threshold_percentages

    content {
      threshold_percent = threshold_rules.value
      spend_basis       = "CURRENT_SPEND"
    }
  }

  all_updates_rule {
    schema_version                   = "1.0"
    monitoring_notification_channels = var.monitoring_notification_channels
    disable_default_iam_recipients   = var.disable_default_iam_recipients
  }
}
