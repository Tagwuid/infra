mock_provider "google" {}

run "creates_monthly_project_budget" {
  command = plan

  variables {
    billing_account_id = "000000-000000-000000"
    project_number     = "123456789012"
    monthly_budget_amount = {
      units = "250"
      nanos = 50000000
    }
  }

  assert {
    condition     = toset(google_billing_budget.this.budget_filter[0].projects) == toset(["projects/123456789012"])
    error_message = "The budget must be scoped to the requested project number."
  }

  assert {
    condition     = google_billing_budget.this.budget_filter[0].calendar_period == "MONTH"
    error_message = "The budget must use a monthly calendar period."
  }

  assert {
    condition     = toset([for rule in google_billing_budget.this.threshold_rules : rule.threshold_percent]) == toset([0.5, 0.9, 1.0])
    error_message = "The default budget alert thresholds must be 50%, 90%, and 100%."
  }

  assert {
    condition     = google_billing_budget.this.amount[0].specified_amount[0].units == "250" && google_billing_budget.this.amount[0].specified_amount[0].nanos == 50000000
    error_message = "The budget must preserve the configured amount."
  }
}

run "rejects_negative_budget_amount" {
  command = plan

  variables {
    billing_account_id = "000000-000000-000000"
    project_number     = "123456789012"
    monthly_budget_amount = {
      units = "-1"
      nanos = 0
    }
  }

  expect_failures = [var.monthly_budget_amount]
}
