# Z11 Gap Analysis: Dev Environment Wiring

Reviewed against latest `main` at `c3c522ab0c427f427d6c7dae43ca6627fc2caf2f` and plan sections 1, 2, 6.2, and 6.3.

## Summary

| State | Count |
|---|---:|
| DONE | 8 |
| PARTIAL | 5 |
| MISSING | 4 |
| WRONG | 2 |

## Requirements

| Requirement | State | Evidence | Result of follow-up |
|---|---|---|---|
| GCS backend prefix `dev` | MISSING | `terraform/environments/dev/providers.tf` had no backend | Added |
| Exact Terraform/provider pins | WRONG | Broad `>=`/`~>` constraints were present | Added exact pins |
| Project-services module wired | MISSING | Dev main did not call project-services | Added |
| Network module wired | DONE | Dev main calls network and passes `network_id` to data modules | Preserved |
| Service-accounts module wired | DONE | Dev main calls service-accounts | Updated to consume complete outputs |
| Secrets module wired | PARTIAL | Existing module received existing secret IDs and hardcoded SA emails | Updated to Z7 email outputs and complete Z8 inputs |
| Artifact Registry wired | MISSING | Dev main did not call artifact-registry | Added with sa-ci email |
| Cloud SQL wired | DONE | Dev main calls Cloud SQL with network ID | Preserved |
| Redis wired | DONE | Dev main calls Redis with network and Redis secret output | Preserved |
| R2/CDN wired | DONE | Dev main calls R2 and CDN | Preserved |
| Hager compute placeholders | MISSING | No compute modules exist in main | Added commented TODO placeholders |
| Common labels | WRONG | Redis labels used `environment` instead of app/env/component/managed_by | Updated Redis labels |
| Dependency order | PARTIAL | Some dependencies exist; compute/task modules absent | Documented placeholder order |
| No duplicate resources | DONE | Root modules only compose modules | Preserved |
| Interface names | PARTIAL | Existing cross-module names mostly match network/secret outputs; Cloud SQL and Redis names need teammate review | Follow-up preserves existing interfaces |
| Standard environment validation/test | MISSING | No environment mock test existed | TODO follow-up test should be added before merge |

## Follow-up PR

Branch: `feat/z11-complete-dev`

## Dependency Status

This branch includes the unmerged Z1, Z5, Z6, Z7, Z8, and Z9 work because Z11 depends on their interfaces. PRs for those dependencies should be reviewed before Z11 merges.

## Remaining

- A8 Cloud Run Job, A5 Cloud Tasks, H2-H8 compute modules, and Z12 integration do not exist.
- The live URL and ticket public key remain TODO-CONFIRM placeholders.
- State backend migration cannot be verified until the state bucket exists and the bucket is authorized.
