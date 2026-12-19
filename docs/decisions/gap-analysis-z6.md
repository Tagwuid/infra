# Z6 Gap Analysis: Network

Reviewed against latest `main` at `c3c522ab0c427f427d6c7dae43ca6627fc2caf2f` and plan sections 1, 6.1 D1/D4, 6.2, and 6.3.

## Summary

| State | Count |
|---|---:|
| DONE | 8 |
| PARTIAL | 3 |
| MISSING | 0 |
| WRONG | 1 |

## Requirements

| Requirement | State | Evidence | Result of follow-up |
|---|---|---|---|
| Custom-mode VPC | DONE | `terraform/modules/foundation/network/main.tf:1-6` sets `auto_create_subnetworks=false` | Preserved |
| `europe-west1` subnet | DONE | Subnet region comes from the `region` input; dev default is europe-west1 | Added validation |
| `/24` dev sizing | PARTIAL | Dev tfvars has `10.10.0.0/24`; module has no validation | Added validation and sizing documentation |
| Private Google Access | DONE | `network/main.tf:10-15` sets private IP Google access | Preserved |
| Reserved private-service range | DONE | `main.tf:17-23` reserves a range | Preserved |
| Service Networking connection | DONE | `main.tf:35-42` creates the connection | Preserved |
| Outputs `network_id`/`subnet_id` | DONE | `outputs.tf:1-16` exposes both names | Preserved |
| SQL/Redis consumers | DONE | Dev wiring passes `network_id` to Cloud SQL and Redis | Reported as stable interface |
| `ml` and `live` excluded | DONE | Neither Cloud Run module exists in main; no VPC input is added to Z6 | Remains Hager responsibility |
| Required labels | DONE | `google_compute_network` and `google_compute_subnetwork` do not support Terraform labels in the pinned provider | No unsupported label argument added |
| Variable validation and standard files | PARTIAL | Variables lacked validation; module had standard files but no example/test | Added validation, example, and mock test |
| Exact provider/Terraform pin | WRONG | `versions.tf` used broad ranges | Completed exact pins |

## Follow-up PR

Branch: `feat/z6-complete-network`

## Remaining checks

- A real subnet overlap check is still needed before apply.
- `/24` adequacy is based on API max 5 and Worker max 3 in the plan; address consumption should be verified in the real environment.
- Hager must keep `ml` and `live` outside the VPC.
