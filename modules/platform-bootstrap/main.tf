# Platform bootstrap: CNI → Gateway → Git auth → GitOps.
# Провайдери (helm, kubernetes, github) успадковуються від root-модуля.

locals {
  ssh_auth = var.git.auth == "ssh-deploy-key"
}

# Layer 2a: CNI (Cilium eBPF, kube-proxy replacement)
module "cilium" {
  source = "../cni-cilium"
  count  = var.cni.enabled ? 1 : 0

  chart_version            = var.cni.chart_version
  k8s_service_host         = var.cluster.api_host
  k8s_service_port         = var.cluster.api_port
  ipam_mode                = var.cni.ipam_mode
  operator_replicas        = var.cni.operator_replicas
  hubble_enabled           = var.cni.hubble_enabled
  l2_announcements_enabled = var.cni.l2_announcements_enabled
  # спершу overrides від distro (контракт), поверх — явні з env
  extra_values = merge(var.cluster.cni_values, var.cni.extra_values)
}

# Layer 2b: Gateway API (dedicated Envoy Gateway)
module "gateway" {
  source     = "../envoy-gateway"
  count      = var.gateway.enabled ? 1 : 0
  depends_on = [module.cilium]

  chart_version = var.gateway.chart_version
  namespace     = var.gateway.namespace
}

# Layer 2c: Git auth (SSH deploy key) — лише для auth=ssh-deploy-key
module "git" {
  source = "../git-github"
  count  = local.ssh_auth ? 1 : 0

  owner                = var.git.owner
  repository           = var.git.repository
  create_repository    = var.git.create_repository
  deploy_key_title     = "flux-${var.cluster.name}"
  deploy_key_read_only = var.git.deploy_key_read_only
}

# Layer 2d: GitOps (Flux Operator + FluxInstance)
module "flux" {
  source     = "../flux-operator"
  count      = var.flux.enabled ? 1 : 0
  depends_on = [module.cilium, module.gateway]

  namespace        = var.flux.namespace
  operator_version = var.flux.operator_version
  instance_version = var.flux.instance_version
  flux_version     = var.flux.flux_version
  cluster_type     = var.flux.cluster_type
  cluster_vars     = var.flux.cluster_vars

  git_url  = local.ssh_auth ? module.git[0].ssh_url : var.git.url
  git_ref  = var.git.ref
  git_path = var.git.path

  git_ssh_auth_enabled = local.ssh_auth
  git_ssh_private_key  = local.ssh_auth ? module.git[0].ssh_private_key : ""
  git_ssh_public_key   = local.ssh_auth ? module.git[0].ssh_public_key : ""
  git_known_hosts      = local.ssh_auth ? module.git[0].known_hosts : ""
}
