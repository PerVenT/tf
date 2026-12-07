resource "tls_private_key" "deploy" {
  algorithm = "ED25519"
}

resource "github_repository" "this" {
  count = var.create_repository ? 1 : 0

  name               = var.repository
  description        = var.description
  visibility         = var.visibility
  auto_init          = true
  archive_on_destroy = var.archive_on_destroy
}

locals {
  repo_name = var.create_repository ? github_repository.this[0].name : var.repository
}

resource "github_repository_deploy_key" "this" {
  title      = var.deploy_key_title
  repository = local.repo_name
  key        = tls_private_key.deploy.public_key_openssh
  read_only  = var.deploy_key_read_only
}
