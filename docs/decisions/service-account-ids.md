# ADR: service account IDs `sa-ml1` and `sa-ci1`

Status: **proposed**. It needs team confirmation before the first CI apply, because a
later rename would replace the accounts. Date: 2026-12-20. Owner: Zeyad (Z7).

## Context

Team plan 6.2 names the service accounts `sa-api`, `sa-worker`, `sa-ml`, `sa-live`,
`sa-task-invoker` and `sa-ci`, and in the same row says that IDs need at least 6 characters.

GCP enforces `^[a-z](?:[-a-z0-9]{4,28}[a-z0-9])$`, so an account ID has 6 to 30
characters. `sa-ml` and `sa-ci` have 5 characters, and the API rejects them
(`google_service_account` fails at apply, not at plan).

## Options

| Option | IDs | Notes |
|---|---|---|
| A (implemented in Z7) | `sa-ml1`, `sa-ci1` | Smallest change from the plan. The digit carries no meaning |
| B | `sa-mlgpu`, `sa-cipush` | Says what the account is for |
| C | `sa-ml-svc`, `sa-ci-push` | Kebab-case words, longer |

## Decision (proposed)

Option A, unless the team prefers B or C. The change is one line in
`terraform/modules/foundation/service-accounts/main.tf` and costs nothing before the
first apply.

Nothing else hardcodes an email. Consumers read the module outputs
(`ml_email`, `ci_email`, `service_account_emails`), so the choice stays local to Z7.

## Plan update to propose

In 6.2, *Service accounts*, replace the example with:
`sa-api`, `sa-worker`, `sa-ml1`, `sa-live`, `sa-task-invoker`, `sa-ci1`
(or the option chosen). Also add "6–30 characters" next to the existing note.
