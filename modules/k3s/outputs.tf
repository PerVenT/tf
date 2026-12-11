# Universal Cluster Contract — однаковий набір outputs у k3s / k3d / kind / gke
output "name" {
  value = var.cluster_name
}

output "endpoint" {
  value = "https://${local.server_node.public_ip}:6443"
}

output "api_host" {
  description = "Private/internal IP of Kubernetes API server (used by Cilium k8sServiceHost)"
  value       = local.server_node.private_ip
}

output "api_port" {
  value = 6443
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

output "kubeconfig" {
  description = "Ready-to-use kubeconfig YAML pointing to the server public IP"
  value       = local.kubeconfig_raw
  sensitive   = true
}

output "cni_values" {
  description = "Distro-специфічні Helm overrides для CNI (Cilium), які підмішує platform-bootstrap"
  value       = {}
}
