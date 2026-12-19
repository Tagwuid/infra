# Cloudflare R2

Creates private and public R2 buckets and optional per-bucket lifecycle rules.
R2 S3 access credentials are created in Cloudflare and stored in Secret
Manager outside Terraform. A Cloudflare API token is not an R2 S3 credential.

## Inputs

- `account_id`: Cloudflare account ID.
- `private_bucket_name`, `public_bucket_name`: R2 bucket names.
- `jurisdiction`: `default`, `eu`, or `fedramp`; defaults to `default`.
- `location`: R2 location hint; defaults to `weur`.
- `storage_class`: `Standard` or `InfrequentAccess`; defaults to `Standard`.
- `private_lifecycle_enabled`, `public_lifecycle_enabled`: whether to create
  each bucket's deletion lifecycle (both default to `false`).
- `private_bucket_delete_private_objects_after_retention_enabled`,
  `public_bucket_delete_public_objects_after_retention_enabled`: whether each
  rule is active if created (both default to `true`).
- `private_retention_days`, `public_retention_days`: lifecycle retention
  periods; default to 30 and 365 days respectively.

## Outputs

- `private_bucket_name`, `public_bucket_name`: bucket names.
- `endpoint`: S3-compatible endpoint for the configured jurisdiction.

## Add R2 S3 credentials

Create an R2 S3 access key in Cloudflare and scope it to only the required
buckets. The foundation secrets module creates the Secret Manager containers
and grants API and Worker access. Use its `r2_access_key_id_secret_id` and
`r2_secret_access_key_secret_id` outputs as the secret IDs below. Add the access
key ID and secret access key out of band; never put their values in Terraform or
the repository:

```sh
gcloud secrets versions add <access-key-id-secret-id> --data-file=-
gcloud secrets versions add <secret-access-key-secret-id> --data-file=-
```

Provide each value through standard input. Keep the values out of Terraform
state, variables, and command arguments.
