# Cloud SQL settings

This records the settings currently applied to the development Cloud SQL
instance. It is not a production sizing decision.

- Engine: PostgreSQL 15, Enterprise edition.
- Sizing: `db-custom-1-3840`, 10 GB SSD disk with automatic disk resizing.
- Availability: zonal; high availability is disabled in dev.
- Automated backups: enabled, start time `01:00`, retain 14 backups.
- Point-in-time recovery: enabled, with 7 days of transaction-log retention.
- Network and transport: private IP only; encrypted connections required.
- Deletion protection: disabled in dev to permit test-resource cleanup.

These settings match the Terraform state inspected for the applied dev
instance. Production sizing, high availability, and deletion protection require
a separate decision.
