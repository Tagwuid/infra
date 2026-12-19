# Cloud SQL

Creates the PostgreSQL instance and application database. The database name is
non-sensitive and is passed as a normal input/output; this module does not
create a database user or read Secret Manager values.

## Inputs

- `name`, `region`, `network_id`, `tier`: instance configuration.
- `db_name`: non-sensitive database name.
- `disk_size_gb`, `high_availability`, `deletion_protection`: optional settings.

## Outputs

- `connection_name`, `private_ip`: connection details.
- `db_name`: database name for plain Cloud Run environment configuration.

## Database user TODO

Create the database user once outside Terraform using the username and password
stored in Secret Manager. The approach remains an open decision:

1. Terraform reads the secret and creates the user (the password then enters
   Terraform state).
2. Keep the one-time manual user creation outside Terraform.
3. Use IAM database authentication and do not manage a password.

## Add the secret values

The secret containers are owned by the
[`foundation/secrets`](../../foundation/secrets/README.md) module. Add each
credential value out of band with:

```sh
gcloud secrets versions add <secret-id> --data-file=-
```

Provide the value through standard input; do not put it in Terraform or the
repository.
