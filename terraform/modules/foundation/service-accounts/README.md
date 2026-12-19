# Foundation service accounts

Creates the API and Worker service accounts for the dev environment. This
module creates identities only; it does not create service-account keys or
grant project-wide roles. The secrets module grants each identity
`roles/secretmanager.secretAccessor` on its managed secrets.

## Inputs

- `project_id`: Google Cloud project where the accounts are created.

## Outputs

- `api_email`: API service-account email.
- `worker_email`: Worker service-account email.
