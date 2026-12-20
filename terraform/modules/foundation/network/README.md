# network (Z6)

Custom-mode VPC, one regional subnet and private service access. Owner: Zeyad.

- **Cloud SQL** (private IP only, D4) and **Memorystore** attach to the two reserved
  `VPC_PEERING` ranges through the Service Networking peering.
- **api** and **worker** reach them through Cloud Run Direct VPC egress on the subnet
  (`PRIVATE_RANGES_ONLY`, set in `cloud-run-service`). **live** and **ml** do not use the VPC.
- No firewall rules are created: the default implied rules deny ingress and allow egress, which is
  what Direct VPC egress needs.

## Sizing

Direct VPC egress takes subnet addresses per instance; plan for about **2 x the sum of
`max_instances`** of the services on the subnet, plus the migration job. The dev default `/24`
(252 usable addresses) is far above dev limits (`api` + `worker` max 3). The validation accepts
`/20` to `/26` in RFC 1918 space. The reserved ranges cannot shrink after creation.

## Inputs

| Name | Type | Default | Description |
|---|---|---|---|
| `project_id` | `string` | - | `tagwuid-<env>` (optional D2 suffix) |
| `env` | `string` | `dev` | label value |
| `network_name` | `string` | - | VPC name |
| `subnet_name` | `string` | - | subnet name |
| `region` | `string` | `europe-west1` | or fallback `europe-west4` |
| `subnet_cidr` | `string` | `10.10.0.0/24` | RFC 1918, network address, /20-/26 |
| `private_services_range_name` | `string` | - | name of the first reserved /24 |
| `private_services_prefix_length` | `number` | `20` | size of the second reserved range (16-24) |

## Outputs

| Name | Description |
|---|---|
| `network_id` | `projects/<p>/global/networks/<name>`; waits for the peering (use it for Cloud SQL / Redis) |
| `network_name`, `network_self_link` | for Cloud Run `vpc_access.network` |
| `subnet_id` | subnet self-link (existing interface) |
| `subnet_name` | for Cloud Run `vpc_access.subnetwork` |
| `private_services_range_name`, `private_services_extra_range_name` | reserved ranges |

## Notes

- The peering uses `deletion_policy = "ABANDON"`: deleting it fails while Cloud SQL or Redis still
  hold addresses, so a destroy abandons it instead of failing.
- Renaming the network, subnet or ranges replaces them and, through `network_id`, forces
  **replacement of Cloud SQL and Redis**. Treat the names as fixed once applied.
