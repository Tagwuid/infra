# Memorystore for Redis

Creates a private Memorystore for Redis instance. Development defaults use the
lower-cost BASIC tier and 1 GB of memory. The instance uses Redis AUTH and
server-side TLS encryption and is accessible only through the authorized VPC
network.

## Inputs

- `name`: Redis instance name.
- `region`: GCP region.
- `network_id`: VPC network authorized to reach Redis.
- `tier`: `BASIC` or `STANDARD_HA`; defaults to `BASIC`.
- `memory_size_gb`: instance memory size; defaults to 1 GB.
- `redis_version`: Redis engine version. Defaults to `REDIS_7_2`.

## Outputs

- `host`, `port`: connection details for API and Worker environment configuration.
- `auth_string`: sensitive Redis AUTH credential.
