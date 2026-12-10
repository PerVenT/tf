variable "chart_version" {
  type        = string
  default     = "1.20.5"
  description = "Cilium Helm chart version"
}

variable "k8s_service_host" {
  type        = string
  description = "Kubernetes API host, видимий ізсередини кластера (Cluster Contract: api_host)"
}

variable "k8s_service_port" {
  type        = number
  default     = 6443
  description = "Kubernetes API port (Cluster Contract: api_port)"
}

variable "ipam_mode" {
  type        = string
  default     = "kubernetes"
  description = "IPAM: kubernetes (podCIDR від kube-controller-manager — kind/k3d/k3s) або cluster-pool"

  validation {
    condition     = contains(["kubernetes", "cluster-pool"], var.ipam_mode)
    error_message = "ipam_mode must be kubernetes or cluster-pool."
  }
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
  description = "Cilium L2 Announcements для LoadBalancer IP (bare-metal / Hyper-V / docker-мережа kind/k3d). Пул і політику (CiliumLoadBalancerIPPool, CiliumL2AnnouncementPolicy) клади у GitOps"
}

variable "extra_values" {
  type        = any
  default     = {}
  description = "Додаткові Helm values (deep merge поверх базових) — escape hatch для навчальних експериментів"
}
