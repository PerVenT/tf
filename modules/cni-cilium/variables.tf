variable "chart_version" {
  type        = string
  default     = "1.20.5"
  description = "Cilium Helm chart version"
}

variable "k8s_service_host" {
  type        = string
  description = "Kubernetes API server host/IP (required when kubeProxyReplacement = true)"
}

variable "k8s_service_port" {
  type        = number
  default     = 6443
  description = "Kubernetes API server port"
}

variable "operator_replicas" {
  type        = number
  default     = 1
  description = "Cilium operator replica count (1 for single-node/dev, 2 for HA)"
}

variable "hubble_enabled" {
  type        = bool
  default     = true
  description = "Enable Hubble observability relay and UI"
}

variable "l2_announcements_enabled" {
  type        = bool
  default     = false
  description = "Enable Cilium L2 Announcements for bare-metal / Hyper-V LoadBalancer IPs"
}
