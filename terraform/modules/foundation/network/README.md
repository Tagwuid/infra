# Network

Creates the Tagwuid custom-mode VPC and regional subnet for Direct VPC egress.

- Region: `europe-west1`
- Default subnet: `10.10.0.0/24`
- Private Google Access: enabled
- Private Service Access: reserved ranges plus a `servicenetworking.googleapis.com` connection
- Cloud SQL and Redis consume `network_id` and `subnet_id`
- `ml` and `live` do not use this VPC

The dev `/24` is sufficient for the stated API maximum 5 and Worker maximum 3, subject to real address allocation and project/network limits. Confirm no overlapping connected networks before apply.

## Outputs

- `network_id`
- `network_name`
- `subnet_id`
- `private_services_range_name`
- `private_services_extra_range_name`
