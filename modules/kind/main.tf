resource "kind_cluster" "this" {
  name       = var.cluster_name
  node_image = var.node_image != "" ? var.node_image : null

  # Без CNI ноди лишаються NotReady, доки не встановлено Cilium → інакше apply зависне
  wait_for_ready = !var.cilium_mode


  kind_config {
    kind        = "Cluster"
    api_version = "kind.x-k8s.io/v1alpha4"

    networking {
      api_server_address  = var.listen_address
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
