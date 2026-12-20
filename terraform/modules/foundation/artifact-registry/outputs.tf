output "registry_id" {
  description = "Repository ID (containers)."
  value       = google_artifact_registry_repository.containers.repository_id
}

output "registry_path" {
  description = "Image path prefix: <region>-docker.pkg.dev/<project>/containers."
  value       = "${google_artifact_registry_repository.containers.location}-docker.pkg.dev/${google_artifact_registry_repository.containers.project}/${google_artifact_registry_repository.containers.repository_id}"
}

output "image_repositories" {
  description = "Image name => full path without tag: backend (api, worker), ai (ml), live."
  value = {
    for image in ["backend", "ai", "live"] :
    image => "${google_artifact_registry_repository.containers.location}-docker.pkg.dev/${google_artifact_registry_repository.containers.project}/${google_artifact_registry_repository.containers.repository_id}/${image}"
  }
}
