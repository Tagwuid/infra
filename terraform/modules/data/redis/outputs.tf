output "host" {
  description = "The Redis instance hostname."
  value       = google_redis_instance.main.host
}

output "port" {
  description = "The Redis instance port."
  value       = google_redis_instance.main.port
}

output "server_ca_certs" {
  description = "CA certificates for verifying the TLS connection."
  value       = google_redis_instance.main.server_ca_certs[*].cert
}