# secrets (Z8)

Secret Manager **containers** and who may read them. Owner: Zeyad. Secret **values are never in
this repository or in Terraform** (the only exception is `REDIS_AUTH`, whose version the `redis`
module writes; see "Known issue").

| Secret (= env var name) | Readers | Value comes from |
|---|---|---|
| `DATABASE_URL` | api, worker | admin, after creating the DB user (A2 README) |
| `DB_USERNAME`, `DB_PASSWORD` | api, worker | admin; TODO-CONFIRM: drop if the backend only reads `DATABASE_URL` |
| `REDIS_AUTH` | api, worker | written by `redis` (A3) |
| `REDIS_CA` | api, worker | **missing**: A3 must add the CA version (name TODO-CONFIRM) |
| `R2_ACCESS_KEY_ID`, `R2_SECRET_ACCESS_KEY` | api, worker | R2 S3 key scoped to the Tagwuid buckets (A4) |
| `TICKET_SIGNING_KEY` | **api only** | private key; `live` gets the public key as plain env var `TICKET_PUBLIC_KEY` |
| `SUPABASE_URL`, `SUPABASE_ANON_KEY`, `SUPABASE_SERVICE_ROLE_KEY` | api | Supabase project (D3); names TODO-CONFIRM |
| `PUSH_NOTIFICATION_TOKEN` | api | push provider (D12); name and reader TODO-CONFIRM |

`ml` and `live` can never be readers: `accessor_emails` accepts exactly `api` and `worker`, and a
validation keeps `TICKET_SIGNING_KEY` api-only. Payloads are stored only in `europe-west1` (D1).

## Adding a value (out of band)

Add values **before H3/H4** (api, worker), or those services fail to start. Type or pipe the value
on standard input, never as an argument:

```sh
gcloud secrets versions add DATABASE_URL --project=tagwuid-dev --data-file=-
# paste the value, then Ctrl-D (Ctrl-Z Enter on Windows)
```

Check without printing the value: `gcloud secrets versions list DATABASE_URL --project=tagwuid-dev`.

## Inputs

| Name | Type | Default | Description |
|---|---|---|---|
| `project_id` | `string` | - | `tagwuid-<env>` |
| `env` | `string` | `dev` | label |
| `replica_locations` | `list(string)` | `["europe-west1"]` | payload regions |
| `accessor_emails` | `map(string)` | - | exactly `{ api = ..., worker = ... }` |
| `secrets` | `map(object({ description, accessors }))` | table above | validated UPPER_SNAKE_CASE |

## Outputs

`secret_ids` (name => full ID), `secret_names` (name => short ID), and the individual
`database_url_secret_id`, `cloud_sql_db_user_secret_id`, `cloud_sql_db_password_secret_id`,
`redis_auth_secret_id`, `redis_ca_secret_id`, `ticket_signing_key_secret_id`,
`r2_access_key_id_secret_id`, `r2_secret_access_key_secret_id`.

## Notes

- Secrets have `prevent_destroy`: removing one from the map fails the plan on purpose. To retire a
  secret, first remove the lifecycle guard in a reviewed PR.
- Renaming = new secret; values must be re-added.
- **Migration from main**: `main` named the containers `tajweed-dev-cloud-sql-db-user`,
  `tajweed-dev-redis-auth`, etc. If they were applied, the first plan destroys them and creates the
  UPPER_SNAKE_CASE names above (rule 6.2). Re-add the values afterwards.
- **Known issue (A3, Abdo)**: the `redis` module writes `REDIS_AUTH` through Terraform, so the AUTH
  string is in Terraform state, and refreshing that secret version needs
  `secretmanager.versions.access`, which the read-only plan identity does not have. Tracked in
  `docs/decisions/final-audit.md`.
