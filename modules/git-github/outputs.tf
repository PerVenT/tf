# Universal Git Contract consumed by modules/flux-operator (mirrorable to modules/git-gitlab)
output "repository" {
  value = local.repo_name
}

output "ssh_url" {
  value = "ssh://git@github.com/${var.owner}/${local.repo_name}.git"
}

output "http_url" {
  value = "https://github.com/${var.owner}/${local.repo_name}.git"
}

output "ssh_private_key" {
  value     = tls_private_key.deploy.private_key_openssh
  sensitive = true
}

output "ssh_public_key" {
  value = tls_private_key.deploy.public_key_openssh
}

output "known_hosts" {
  description = "Verified GitHub SSH ED25519 host key"
  value       = "github.com ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIOMqqnkVzrm0SdG6UOoqKLsabgH5C9okWi0dh2l9GKJl"
}
