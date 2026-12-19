# Z7 Gap Analysis: IAM and Service Accounts

Reviewed against latest `main` at `c3c522ab0c427f427d6c7dae43ca6627fc2caf2f` and plan sections 2, 6.2, 6.3, and D9.

## Summary

| State   | Count |
| ------- | ----: |
| DONE    |     3 |
| PARTIAL |     2 |
| MISSING |     5 |
| WRONG   |     2 |

## Requirements

| Requirement                                  | State   | Evidence                                                                                                     | Result of follow-up                                                            |
| -------------------------------------------- | ------- | ------------------------------------------------------------------------------------------------------------ | ------------------------------------------------------------------------------ |
| Exactly six plan identities                  | WRONG   | `terraform/modules/foundation/service-accounts/main.tf:1-13` created only `tajweed-api` and `tajweed-worker` | Completed: api, worker, ml, live, task-invoker, and ci identities              |
| account IDs `sa-*`                           | WRONG   | `main.tf:3,10` used `tajweed-api` and `tajweed-worker`                                                       | Completed with GCP exceptions: `sa-ml1`/`sa-ml` and `sa-ci1`/`sa-ci`            |
| No primitive roles                           | DONE    | No owner/editor/viewer role grant existed in the module                                                      | Preserved; no primitive role added                                             |
| sa-api can enqueue tasks                     | MISSING | No project-level or resource-level Cloud Tasks role was present                                              | Completed: `roles/cloudtasks.enqueuer`                                         |
| sa-api can impersonate sa-task-invoker       | MISSING | No `iam.serviceAccountUser` binding was present                                                              | Completed with resource-level binding                                          |
| sa-ml has no data/secret roles               | MISSING | sa-ml did not exist, and no explicit data roles existed                                                      | Completed: no binding is created in Z7                                         |
| sa-live has no data/secret roles             | MISSING | sa-live did not exist                                                                                        | Completed: no binding is created in Z7                                         |
| Invoker bindings belong to cloud-run-service | PARTIAL | No Cloud Run module exists in main; Z7 contains no invoker binding                                           | Hager task remains; Z7 does not add invoker bindings                           |
| Individual email outputs                     | PARTIAL | `api_email` and `worker_email` existed                                                                       | Completed: ml, live, task-invoker, and ci outputs added                        |
| Map-style email output                       | MISSING | No map output existed                                                                                        | Completed: `service_account_emails`                                            |
| Standard module files and example/test       | PARTIAL | README/versions existed but no example or Terraform test                                                     | Completed: example and mock test added                                         |
| Exact provider/Terraform pin                 | WRONG   | `versions.tf` used broad ranges                                                                              | Completed: exact repository pins                                               |

## Follow-up PR

Branch: `feat/z7-complete-service-accounts`

## Remaining outside Z7

- Hager must add service invoker bindings in `cloud-run-service`.
- The logical `sa-ml` / `sa-ci` display names use GCP account IDs `sa-ml1` / `sa-ci1` because GCP requires at least six characters.
- No WIF or Artifact Registry binding is created in Z7; Z5 and Z9 own those relationships.
