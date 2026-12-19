# Z8 Gap Analysis: Secret Manager

Reviewed against latest `main` at `c3c522ab0c427f427d6c7dae43ca6627fc2caf2f` and plan sections 2, 6.2, 6.3, D9, and D11.

## Summary

| State | Count |
|---|---:|
| DONE | 6 |
| PARTIAL | 4 |
| MISSING | 7 |
| WRONG | 2 |

## Requirements

| Requirement | State | Evidence | Result of follow-up |
|---|---|---|---|
| Containers only, no values | DONE | Main module creates Secret Manager secrets and IAM bindings, not values | Preserved |
| Per-secret IAM | DONE | Secret IAM is created per secret, not project-wide | Preserved and expanded |
| `DATABASE_URL` | MISSING | Main only has split DB username/password names | Added |
| `REDIS_AUTH` | PARTIAL | Present but variable/default ID is not UPPER_SNAKE in dev | Normalized in Z8 default |
| `REDIS_CA` | MISSING | No Redis CA secret existed | Added |
| `TICKET_SIGNING_KEY` private key | MISSING | No ticket secret existed | Added, API-only binding |
| `TICKET_PUBLIC_KEY` env var | MISSING | No public-key variable or environment output existed | Z8 intentionally does not store as secret; Z11/compute must pass as env var |
| R2 credentials | PARTIAL | Existing access-key and secret-key secrets exist | Names normalized to UPPER_SNAKE defaults |
| Supabase secrets | MISSING | No Supabase secret containers existed | TODO-CONFIRM placeholders for URL/anon/service-role names added |
| Push token | MISSING | No push secret existed | TODO-CONFIRM placeholder added |
| API/Worker access matrix | PARTIAL | Existing API/Worker accessors covered database, Redis, R2 | Expanded; ticket/Supabase/push are API-only |
| Live/ML no access | DONE | No live/ML bindings existed; follow-up remains binding-free | Preserved |
| Consume Z7 emails | WRONG | Existing module received hardcoded email variables from dev | Z11 must pass Z7 individual/map outputs |
| Labels and exact pins | WRONG | Existing secrets had no labels and broad provider versions | Added labels and exact pins |
| Standard files/example/test | PARTIAL | Main files existed but no example or test | Added |

## TODO-CONFIRM Secret Names

- Supabase URL
- Supabase anon key
- Supabase service-role key
- Push notification token

The module uses clearly named UPPER_SNAKE placeholders and comments; values are never read or written.

## Follow-up PR

Branch: `feat/z8-complete-secrets`
