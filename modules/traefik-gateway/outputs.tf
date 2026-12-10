output "release_name" {
  value = helm_release.traefik.name
}

output "namespace" {
  value = helm_release.traefik.namespace
}

output "gateway_class_name" {
  value = var.gateway_class_name
}
