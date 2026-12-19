# Foundation secrets

Creates Secret Manager containers for the Cloud SQL database username and
password, plus secret-level accessor grants for the API and Worker service
accounts only. It does not create secret versions or accept secret values as
Terraform inputs.

## Inputs

- `project_id`: project where the secrets are created.
- `cloud_sql_db_user_secret_id`: Secret Manager ID for the DB username.
- `cloud_sql_db_password_secret_id`: Secret Manager ID for the DB password.
- `api_service_account_email`, `worker_service_account_email`: service account
  emails from the `service-accounts` module.

## Outputs

- `cloud_sql_db_user_secret_id`, `cloud_sql_db_password_secret_id`: full secret
  resource IDs for use by `cloud-run-service`.

## Add the secret values

After applying this module, add each value out of band. Do not put secret values
in Terraform variables, state-bound outputs, or repository files:

```sh
gcloud secrets versions add <secret-id> --data-file=-
```

Run the command once for each secret ID and provide its value through standard
input. This module grants access to API and Worker only; ML and Live receive no
secret access.
