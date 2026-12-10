resource "kind_cluster" "this" {
  name       = var.cluster_name
  node_image = var.k8s_version != "" ? "kindest/node:${var.k8s_version}" : null

  # Без CNI ноди лишаються NotReady, доки не встановлено Cilium → інакше apply зависне
  wait_for_ready = !var.cilium_mode

  lifecycle {
    precondition {
      condition     = var.allow_remote_docker || local.docker_is_local
      error_message = "Docker endpoint '${local.docker_endpoint}' не локальний. Перемкнись: `docker context use default` (або export DOCKER_HOST=unix:///var/run/docker.sock), або явно задай allow_remote_docker = true."
    }
  }

  kind_config {
    kind        = "Cluster"
    api_version = "kind.x-k8s.io/v1alpha4"

    networking {
      api_server_address  = "127.0.0.1"
      api_server_port     = var.api_port
      pod_subnet          = var.pod_subnet
      service_subnet      = var.service_subnet
      disable_default_cni = var.cilium_mode
      kube_proxy_mode     = var.cilium_mode ? "none" : "iptables"
    }

    # Ingress-нода: сюди приходять host-порти 80/443 (Envoy з hostNetwork має шедулитись тут)
    node {
      role   = "control-plane"
      labels = { "ingress-ready" = "true" }

      extra_port_mappings {
        container_port = 80
        host_port      = var.http_port
        listen_address = "127.0.0.1"
      }
      extra_port_mappings {
        container_port = 443
        host_port      = var.https_port
        listen_address = "127.0.0.1"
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
