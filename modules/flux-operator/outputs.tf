output "namespace" {
  value = var.namespace
}

output "operator_version" {
  value = helm_release.flux_operator.version
}

output "instance_name" {
  value = helm_release.flux_instance.name
}
