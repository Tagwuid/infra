# R2 CDN

Attaches a Cloudflare custom domain to a public R2 bucket. The provider's
`cloudflare_r2_custom_domain` resource manages the R2 custom-domain connection;
Cloudflare provisions the associated DNS record. Do not add a duplicate DNS
record for the same R2 custom domain.

## Inputs

- `account_id`: Cloudflare account ID.
- `zone_id`: Cloudflare zone ID.
- `public_bucket_name`: R2 bucket to publish.
- `public_domain`: custom domain used for delivery.
- `enabled`: whether delivery is enabled.
- `minimum_tls`: minimum accepted TLS version; defaults to `1.2`.

## Outputs

- `public_url`: HTTPS URL.
- `ownership_status`, `ssl_status`: Cloudflare provisioning status.

## Cache, TLS, and DNS prerequisites

The custom domain uses Cloudflare's default cache behavior for eligible file
types. This module does not add a zone-wide cache rule or change settings for
other hostnames, so it does not alter the separate live WebSocket service.
Minimum TLS defaults to `1.2`.

The domain must be an active zone in the same Cloudflare account as the R2
bucket. Disable DNSSEC at the registrar and update nameservers there manually
before waiting for the zone to become **Active**. Name.com parked A records
(`91.195.240.94`) are not a production origin.
