output "name" {
  value = kind_cluster.this.name
}

output "endpoint" {
  description = "API endpoint для TF/kubectl з хоста"
  value       = replace(kind_cluster.this.endpoint, "https://0.0.0.0:", "https://${local.api_connect}:")
}

output "ca_certificate" {
  value     = kind_cluster.this.cluster_ca_certificate
  sensitive = true
}

output "client_certificate" {
  value     = kind_cluster.this.client_certificate
  sensitive = true
}

output "client_key" {
  value     = kind_cluster.this.client_key
  sensitive = true
}

output "token" {
  value     = null
  sensitive = true
}

output "api_host" {
  description = "API host, видимий ізсередини кластера (Cilium k8sServiceHost) — DNS-імʼя контейнера в docker-мережі kind"
  value       = "${kind_cluster.this.name}-control-plane"
}

output "api_port" {
  value = 6443
}

output "kubeconfig" {
  value     = replace(kind_cluster.this.kubeconfig, "https://0.0.0.0:", "https://${local.api_connect}:")
  sensitive = true
}

output "cni_values" {
  description = "Distro-специфічні Helm overrides для CNI (Cilium), які підмішує platform-bootstrap"
  value       = {}
}
