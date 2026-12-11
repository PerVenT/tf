# Universal Cluster Contract — однаковий набір outputs у k3s / k3d / kind / gke
output "name" {
  value = var.cluster_name
}

output "endpoint" {
  description = "API endpoint для TF/kubectl (відомий уже на plan)"
  value       = local.endpoint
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

output "cni_values" {
  description = "Distro-специфічні Helm overrides для CNI (Cilium), які підмішує platform-bootstrap"
  value = {
    # Ноди k3d — контейнери з приватним cgroupns. Автомонтування Cilium (nsenter лише в mount ns)
    # монтує cgroup2 з коренем у pod-і самого агента → socket-LB не бачить pod-ів і ClusterIP не працює.
    # Беремо корінь cgroup ноди напряму.
    cgroup = {
      autoMount = { enabled = false }
      hostRoot  = "/sys/fs/cgroup"
    }
  }
}
