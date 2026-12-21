# Monthly budget alert

Creates a monthly Cloud Billing budget scoped to one project, with spend alerts at 50%, 90%,
and 100% by default. Thresholds notify billing account administrators and users unless that
default is disabled; optional Cloud Monitoring notification channels can also be supplied.

The budget is an alert, not a spending cap. It does not stop resources or prevent charges.
Budget amounts use the billing account's currency, and `project_number` must be the numeric
project number (not the project ID).

## Usage

```hcl
module "monthly_budget" {
  source = "../../modules/monitoring/budget"

  billing_account_id = var.billing_account_id
  project_number     = var.project_number
  monthly_budget_amount = {
    units = "250"
    nanos = 0
  }
  monitoring_notification_channels = var.budget_notification_channels
}
```

Set the monthly amount only after estimating the full production baseline. In particular,
include the production `live` Cloud Run service's continuously provisioned minimum instance
(`min_instances = 1`); its monthly cost depends on the confirmed region, CPU, memory, and billing
mode. Do not use the dev setting of `min_instances = 0` for that estimate.

This module intentionally does not choose a production amount or notification channels. Those
values depend on the billing account, project, completed service-sizing decisions, and the
notification setup.
