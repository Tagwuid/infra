# Terraform state bucket bootstrap

This module creates the first approved local bootstrap resource for the `tagwuid-dev` environment.

- Bucket: `tagwuid-dev-tfstate`
- Region: `europe-west1`
- Uniform bucket-level access: enabled
- Public access prevention: enforced
- Object versioning: enabled
- Noncurrent versions: deleted after 30 days
- Destroy protection: enabled

Run locally once with your own authorized GCP credentials. The module does not create a project or manage billing.

After creation, migrate this bootstrap configuration to a GCS backend:

```bash
terraform init -migrate-state
```

Use the backend prefix `bootstrap/state-bucket` and keep local state outside Git.
