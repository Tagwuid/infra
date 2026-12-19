# Dev environment

This root module wires Secret Manager, Cloud SQL, Redis, R2, and the R2 custom
domain CDN for dev testing. It also creates the dev VPC, regional subnet,
Private Service Access connection, and API/Worker service accounts. It does not
create application services.

## Prerequisites

- 64-bit Terraform 1.5 or newer (the Cloudflare provider does not support the
  installed 32-bit `windows_386` Terraform binary).
- Google Application Default Credentials and the required Google APIs enabled.
- Compute Engine, Service Networking, Cloud SQL, Redis, Secret Manager, and IAM
  APIs enabled in the project.
- `CLOUDFLARE_API_TOKEN` in the environment with permission to manage the
  configured R2 buckets and custom domain.
- A domain in the same Cloudflare account/zone as `cdn_zone_id`; the CDN
  custom domain is enabled by this environment.
- A Cloud SQL tier supported in the selected region and globally unique R2
  bucket names.

## Activate the domain

Before applying the CDN custom domain, disable DNSSEC at Name.com, then update
the domain's nameservers manually at Name.com to the nameservers Cloudflare
assigns. Wait for the Cloudflare zone to show **Active** before running the
Terraform plan. Terraform does not change registrar nameservers or DNSSEC.

The imported `91.195.240.94` Name.com parked A records are not a production
origin. Do not use them as an origin; verify and preserve the actual website
and email DNS records before changing nameservers.

## Test

Copy `dev.tfvars.example` to `dev.tfvars`, replace its placeholders with your
non-secret project/account/zone/domain values, and choose a supported Cloud SQL
tier. Check that the subnet CIDR does not overlap any connected networks.
The local `.tfvars` file is ignored by git. Do not put database
credentials or R2 S3 key values in it.

```sh
terraform init
terraform fmt -check
terraform validate
terraform plan -var-file="dev.tfvars"
```

Review the plan before applying: Cloud SQL and Memorystore incur charges, and
the CDN custom domain will be enabled. Cloud SQL deletion protection is
disabled for this dev environment.

The R2 custom-domain resource attaches the domain to the public bucket and
Cloudflare provisions its DNS record. TLS minimum is 1.2. R2 uses Cloudflare's
default cache behavior for eligible file types; no zone-wide cache rule is
created, so the separate live WebSocket service is not affected.

After the custom domain status and SSL status are active, upload a test object
to the public R2 bucket and request
`https://cdn.tagwuid.app/<file-name>` to verify delivery.

After applying, add Cloud SQL username/password and R2 S3 access key values to
the Secret Manager secret IDs in the outputs, using the procedures in the
corresponding module READMEs. The Redis module currently writes its generated
AUTH value to Secret Manager through Terraform; protect local Terraform state
and never commit it.

Cloud SQL database-user creation remains a one-time manual step; Terraform
creates the database but not the login user.
