resource "helm_release" "flux_operator" {
  name             = "flux-operator"
  repository       = "oci://ghcr.io/controlplaneio-fluxcd/charts"
  chart            = "flux-operator"
  version          = var.operator_version
  namespace        = var.namespace
  create_namespace = true
  wait             = true
  timeout          = 600
}

resource "kubernetes_secret_v1" "git_auth" {
  count      = var.git_ssh_auth_enabled ? 1 : 0
  depends_on = [helm_release.flux_operator]

  metadata {
    name      = "flux-git-auth"
    namespace = var.namespace
  }

  data = {
    identity       = var.git_ssh_private_key
    "identity.pub" = var.git_ssh_public_key
    known_hosts    = var.git_known_hosts
  }
}

locals {
  effective_pull_secret = var.git_ssh_auth_enabled ? kubernetes_secret_v1.git_auth[0].metadata[0].name : var.git_pull_secret

  sync_config = merge(
    {
      kind = "GitRepository"
      url  = var.git_url
      ref  = var.git_ref
      path = var.git_path
    },
    local.effective_pull_secret != "" ? { pullSecret = local.effective_pull_secret } : {}
  )
}

resource "kubernetes_config_map_v1" "cluster_vars" {
  count      = length(var.cluster_vars) > 0 ? 1 : 0
  depends_on = [helm_release.flux_operator]

  metadata {
    name      = "cluster-vars"
    namespace = var.namespace
  }

  data = var.cluster_vars
}

resource "helm_release" "flux_instance" {
  depends_on = [
    helm_release.flux_operator,
    kubernetes_secret_v1.git_auth,
    kubernetes_config_map_v1.cluster_vars,
  ]

  name       = "flux"
  repository = "oci://ghcr.io/controlplaneio-fluxcd/charts"
  chart      = "flux-instance"
  version    = var.instance_version
  namespace  = var.namespace
  wait       = true
  timeout    = 600

  values = [
    yamlencode({
      instance = merge(
        {
          distribution = {
            version  = var.flux_version
            registry = "ghcr.io/fluxcd"
          }
          cluster = {
            type = var.cluster_type
          }
          components = [
            "source-controller",
            "kustomize-controller",
            "helm-controller",
            "notification-controller",
            "image-reflector-controller",
            "image-automation-controller",
          ]
          sync = local.sync_config
        },
        length(var.kustomize_patches) > 0 ? { kustomize = { patches = var.kustomize_patches } } : {}
      )
    })
  ]
}
