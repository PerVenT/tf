locals {
  base_values = {
    kubeProxyReplacement = true
    k8sServiceHost       = var.k8s_service_host
    k8sServicePort       = var.k8s_service_port

    ipam = {
      mode = var.ipam_mode
    }

    # Gateway API обслуговує окремий Envoy Gateway, а не cilium-envoy
    gatewayAPI = {
      enabled = false
    }

    operator = {
      replicas = var.operator_replicas
    }

    l2announcements = {
      enabled = var.l2_announcements_enabled
    }

    # L2 announcements активно використовують leases → піднімаємо ліміти клієнта до API
    k8sClientRateLimit = var.l2_announcements_enabled ? { qps = 50, burst = 100 } : null

    hubble = {
      enabled = var.hubble_enabled
      relay = {
        enabled = var.hubble_enabled
      }
      ui = {
        enabled = var.hubble_enabled
      }
    }
  }
}

resource "helm_release" "cilium" {
  name       = "cilium"
  repository = "https://helm.cilium.io/"
  chart      = "cilium"
  version    = var.chart_version
  namespace  = "kube-system"
  wait       = true
  timeout    = 600

  # Два документи values: Helm робить deep merge, extra_values перекривають базові
  values = [
    yamlencode({ for k, v in local.base_values : k => v if v != null }),
    yamlencode(var.extra_values),
  ]
}
