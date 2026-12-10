variable "cluster_name" {
  type        = string
  description = "Cluster name (kube context буде k3d-<cluster_name>)"
}

variable "k3s_image" {
  type        = string
  default     = ""
  description = "Образ k3s (напр. rancher/k3s:v1.35.5-k3s1). Порожньо = дефолт встановленого k3d"
}

variable "agents" {
  type        = number
  default     = 2
  description = "Кількість agent-нод (крім 1 server)"

  validation {
    condition     = var.agents >= 0
    error_message = "agents must be >= 0."
  }
}

variable "cilium_mode" {
  type        = bool
  default     = true
  description = "Без flannel / network-policy / kube-proxy — під Cilium eBPF з kube-proxy replacement"
}

variable "disable_components" {
  type        = list(string)
  default     = ["traefik", "servicelb"]
  description = "Вбудовані компоненти k3s, які вимикаємо (Envoy Gateway + Cilium їх замінюють)"
}

variable "http_port" {
  type        = number
  default     = 80
  description = "Host-порт → 80 через k3d serverlb (на всі ноди)"
}

variable "https_port" {
  type        = number
  default     = 443
  description = "Host-порт → 443 через k3d serverlb"
}

variable "api_port" {
  type        = number
  default     = 6550
  description = "Host-порт Kubernetes API на 127.0.0.1 (фіксований → endpoint відомий на етапі plan)"
}

variable "node_memory" {
  type        = string
  default     = ""
  description = "Ліміт RAM на ноду (напр. 2g). Порожньо = без ліміту"
}

variable "pod_subnet" {
  type        = string
  default     = "10.42.0.0/16"
  description = "Pod CIDR (k3s --cluster-cidr)"
}

variable "service_subnet" {
  type        = string
  default     = "10.43.0.0/16"
  description = "Service CIDR (k3s --service-cidr)"
}

variable "allow_remote_docker" {
  type        = bool
  default     = false
  description = "Дозволити створення кластера на НЕ локальному docker endpoint (ssh://, tcp://). Захист від випадкового apply у віддалений docker context"
}
