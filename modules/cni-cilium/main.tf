resource "helm_release" "cilium" {
  name       = "cilium"
  repository = "https://helm.cilium.io/"
  chart      = "cilium"
  version    = var.chart_version
  namespace  = "kube-system"
  wait       = true
  timeout    = 600

  values = [
    yamlencode({
      kubeProxyReplacement = true
      k8sServiceHost       = var.k8s_service_host
      k8sServicePort       = var.k8s_service_port

      # Dedicated Envoy Gateway handles Gateway API instead of cilium-envoy
      gatewayAPI = {
        enabled = false
      }

      operator = {
        replicas = var.operator_replicas
      }

      l2announcements = {
        enabled = var.l2_announcements_enabled
      }

      hubble = {
        enabled = var.hubble_enabled
        relay = {
          enabled = var.hubble_enabled
        }
        ui = {
          enabled = var.hubble_enabled
        }
      }
    })
  ]
}
