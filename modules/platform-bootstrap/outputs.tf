output "cilium_version" {
  value = one(module.cilium[*].version)
}

output "gateway_namespace" {
  value = one(module.gateway[*].namespace)
}

output "flux_namespace" {
  value = one(module.flux[*].namespace)
}

output "git_url" {
  value = local.ssh_auth ? module.git[0].ssh_url : var.git.url
}
