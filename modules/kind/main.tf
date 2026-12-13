locals {
  api_addr    = var.api_listen_address != "" ? var.api_listen_address : var.listen_address
  api_connect = local.api_addr == "0.0.0.0" ? "127.0.0.1" : local.api_addr
  oidc        = var.apiserver_auth_config_path != ""
  auth_path   = "/etc/kubernetes/oidc/auth-config.yaml"

  # kubeadm v1beta4 (kind ≥ 0.27 для k8s ≥ 1.31): extraArgs/extraVolumes — списки.
  # Окремі патчі без умов усередині обʼєкта: умова над обʼєктами різної форми змушує OpenTofu
  # уніфікувати типи і перетворює вкладені значення на рядки (readOnly = "true" → kubeadm відкидає конфіг).
  sans_patches = length(var.api_extra_sans) > 0 ? [yamlencode({
    kind      = "ClusterConfiguration"
    apiServer = { certSANs = distinct(concat(["127.0.0.1", "localhost", local.api_addr], var.api_extra_sans)) }
  })] : []
  oidc_patches = local.oidc ? [yamlencode({
    kind = "ClusterConfiguration"
    apiServer = {
      extraArgs    = [{ name = "authentication-config", value = local.auth_path }]
      extraVolumes = [{ name = "oidc", hostPath = local.auth_path, mountPath = local.auth_path, readOnly = true, pathType = "File" }]
    }
  })] : []
  patches = length(concat(local.sans_patches, local.oidc_patches)) > 0 ? concat(local.sans_patches, local.oidc_patches) : null
}

# kind_cluster не бачить змін вмісту змонтованого файлу → хеш як тригер перестворення
resource "terraform_data" "auth_config_hash" {
  input = local.oidc ? filesha256(var.apiserver_auth_config_path) : ""
}

resource "kind_cluster" "this" {
  name       = var.cluster_name
  node_image = var.node_image != "" ? var.node_image : null
  # Без цього провайдер експортує kubeconfig у <cwd>/<name>-config (з адмінськими ключами);
  # kind і так пише контекст у ~/.kube/config — тримаємо одне місце
  kubeconfig_path = pathexpand("~/.kube/config")

  # Без CNI ноди лишаються NotReady, доки не встановлено Cilium → інакше apply зависне
  wait_for_ready = !var.cilium_mode

  lifecycle {
    replace_triggered_by = [terraform_data.auth_config_hash]
  }

  kind_config {
    kind        = "Cluster"
    api_version = "kind.x-k8s.io/v1alpha4"

    networking {
      api_server_address  = local.api_addr
      api_server_port     = var.api_port
      pod_subnet          = var.pod_subnet
      service_subnet      = var.service_subnet
      disable_default_cni = var.cilium_mode
      kube_proxy_mode     = var.cilium_mode ? "none" : "iptables"
    }

    # Ingress-нода: сюди приходять порти 80/443 (Envoy з hostNetwork має шедулитись тут)
    node {
      role   = "control-plane"
      labels = { "ingress-ready" = "true" }

      kubeadm_config_patches = local.patches

      dynamic "extra_mounts" {
        for_each = local.oidc ? [1] : []
        content {
          host_path      = var.apiserver_auth_config_path
          container_path = local.auth_path
          read_only      = true
        }
      }


      extra_port_mappings {
        container_port = 80
        host_port      = var.http_port
        listen_address = var.listen_address
      }
      extra_port_mappings {
        container_port = 443
        host_port      = var.https_port
        listen_address = var.listen_address
      }
    }

    dynamic "node" {
      for_each = range(var.workers)
      content {
        role = "worker"

      }
    }
  }
}
