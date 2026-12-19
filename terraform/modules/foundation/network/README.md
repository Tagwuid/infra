# Foundation network

Creates a custom-mode VPC, one regional subnet, and the Private Service Access
allocation and peering shared by Cloud SQL and Memorystore. The peering
connection includes the existing reserved range and an additional range for
service allocations.

## Inputs

- `project_id`, `network_name`, `subnet_name`, `region`: project and resource
  names/location.
- `subnet_cidr`: subnet IPv4 range. Ensure it does not overlap any existing
  connected networks.
- `private_services_range_name`: name for the existing reserved PSA allocation.
- `private_services_prefix_length`: prefix length for the additional reserved
  range shared by Cloud SQL and Memorystore; defaults to `/20` and must be
  between `/16` and `/24`. `/20` or smaller is recommended because this range
  cannot be shrunk later.

## Outputs

- `network_id`, `network_name`: VPC identifiers.
- `subnet_id`: regional subnet self-link.
- `private_services_range_name`: existing PSA allocation name.

The project must have the Compute Engine and Service Networking APIs enabled.
The existing PSA allocation remains `/24`; the additional range is allocated
without a requested address so Google Cloud selects a free range that does not
overlap the subnet. Cloud SQL and Memorystore share the Service Networking
connection and both reserved ranges. Choose non-overlapping ranges before
applying; reserved PSA ranges cannot be shrunk later.
