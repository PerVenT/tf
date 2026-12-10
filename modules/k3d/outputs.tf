# Universal Cluster Contract — однаковий набір outputs у k3s / k3d / kind / gke
output "name" {
  value = var.cluster_name
}

output "endpoint" {
  description = "API endpoint для TF/kubectl з хоста (фіксований порт → відомий на plan)"
  value       = "https://127.0.0.1:${var.api_port}"
}

output "ca_certificate" {
  value     = base64decode(local.kubeconfig_parsed.clusters[0].cluster["certificate-authority-data"])
  sensitive = true
}

output "client_certificate" {
  value     = base64decode(local.kubeconfig_parsed.users[0].user["client-certificate-data"])
  sensitive = true
}

output "client_key" {
  value     = base64decode(local.kubeconfig_parsed.users[0].user["client-key-data"])
  sensitive = true
}

output "token" {
  value     = null
  sensitive = true
}

output "api_host" {
  description = "API host, видимий ізсередини кластера (Cilium k8sServiceHost) — DNS-імʼя server-контейнера в docker-мережі k3d"
  value       = "k3d-${var.cluster_name}-server-0"
}

output "api_port" {
  value = 6443
}

output "kubeconfig" {
  value     = local.kubeconfig_raw
  sensitive = true
}
