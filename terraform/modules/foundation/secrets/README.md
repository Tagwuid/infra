# Foundation secrets

Creates Secret Manager containers only. It never creates or reads secret values.

## Secret names

- `DATABASE_URL`
- `REDIS_AUTH`
- `REDIS_CA`
- `TICKET_SIGNING_KEY`
- `R2_ACCESS_KEY_ID`
- `R2_SECRET_ACCESS_KEY`
- Existing legacy IDs `DB_USERNAME` and `DB_PASSWORD`
- TODO-CONFIRM: `SUPABASE_URL`, `SUPABASE_ANON_KEY`, `SUPABASE_SERVICE_ROLE_KEY`, `PUSH_NOTIFICATION_TOKEN`

## Access matrix

- API and Worker: database URL/password/username, Redis AUTH/CA, R2 credentials.
- API only: ticket private key, Supabase secrets, push notification token.
- ML and Live: no bindings from this module.

IAM is per-secret. No project-wide Secret Manager role is granted.

## Manual values

Values are added outside Terraform. Example with standard input:

```sh
printf '%s' 'VALUE' | gcloud secrets versions add DATABASE_URL --data-file=-
```

Never paste a value into a shell history, Terraform file, plan, log, or Git commit.

## Inputs and outputs

The module consumes `sa-api` and `sa-worker` emails from Z7. It preserves legacy DB/R2 outputs and adds explicit outputs for the complete secret-name matrix.
