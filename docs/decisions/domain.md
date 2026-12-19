# Reserved domain and CDN

The team's root domain is `tagwuid.app`, registered with Name.com. Its DNS
zone is hosted on Cloudflare.

## Current use

- `cdn.tagwuid.app` serves the public R2 bucket only. Content served there is
  publicly reachable; the private R2 bucket must never receive a custom
  domain.
- The `cloudflare_r2_custom_domain` resource creates the required DNS record.
  Do not create that record manually.
- The CDN custom domain uses a minimum TLS version of 1.2. This configuration
  does not add zone-wide cache rules or change a separate live WebSocket path.
- The CDN module receives `public_domain`, `zone_id`, and `account_id` through
  variables. Real environment values stay in ignored local tfvars files.

Before Cloudflare can activate the zone, disable DNSSEC at Name.com and update
the domain's nameservers there to Cloudflare's assigned nameservers. Wait for
the zone to become Active. Name.com's parked records are not a production
origin.

## Terraform token permissions

The Cloudflare API token used by Terraform needs:

- Account-level **Workers R2 Storage Edit**.
- On this zone only: **Zone Read** and **DNS Edit**.

Do not store the token in this repository or in tfvars files.

## Future hosts — proposals only

The following have not been created and need a team decision before setup:

- An API host, such as `api.tagwuid.app`.
- A public URL for the `live` WebSocket service; this belongs to decision T1.
- Separate dev and production hostnames.
