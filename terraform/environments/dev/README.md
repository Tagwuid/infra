# Dev environment

Wires the existing dev foundation and data modules:

- Project APIs
- Network and Private Service Access
- Complete service-account module
- Secret Manager containers and IAM
- Artifact Registry
- Cloud SQL
- Redis
- R2/CDN

Hager's `cloud-run-service` module and H3-H6 services are intentionally commented TODO placeholders until their interfaces exist. `ml` and `live` do not use the VPC.

## Backend

The dev root uses GCS backend:

```hcl
bucket = "tagwuid-dev-tfstate"
prefix = "dev"
```

## Prerequisites

- Terraform 1.17.3
- Google and Cloudflare providers pinned exactly
- `tagwuid-dev-tfstate` state bucket created and accessible
- Required Google APIs enabled
- `CLOUDFLARE_API_TOKEN` supplied only to the job that needs R2/CDN provider access
- Cloudflare account/zone identifiers and R2 names supplied through ignored tfvars or environment variables

No project is created or managed by this environment.

## TODO-CONFIRM

- Supabase secret names
- Push notification secret name
- Ticket public key value/variable source
- Live URL for API environment wiring
- Health paths for Hager services

## Static test

```sh
terraform init -backend=false
terraform fmt -check
terraform validate
terraform test
```

Do not run a real plan or apply unless explicitly authorized and the state bucket/WIF bootstrap is complete.
