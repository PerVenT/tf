resource "helm_release" "traefik" {
  name             = "traefik"
  repository       = "https://traefik.github.io/charts"
  chart            = "traefik"
  version          = var.chart_version
  namespace        = var.namespace
  create_namespace = true
  wait             = true
  timeout          = 600

  values = [
    yamlencode({
      providers = {
        kubernetesIngress = {
          enabled = false
        }
        kubernetesCRD = {
          enabled             = true
          allowCrossNamespace = true
        }
        kubernetesGateway = {
          enabled = true
        }
      }
      gateway = {
        enabled = false
      }
      gatewayClass = {
        enabled = true
        name    = var.gateway_class_name
      }
      hostNetwork = var.host_network
      # chart >= 43: тип сервісу задається через service.spec
      service = {
        spec = {
          type = var.host_network ? "ClusterIP" : var.service_type
        }
      }
    })
  ]
}
