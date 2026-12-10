variable "cluster_name" {
  type        = string
  description = "Cluster name (kube context буде kind-<cluster_name>)"
}

variable "k8s_version" {
  type        = string
  default     = ""
  description = "Тег образу kindest/node (напр. v1.35.0). Порожньо = дефолтний образ встановленої версії kind"
}

variable "workers" {
  type        = number
  default     = 2
  description = "Кількість worker-нод (крім control-plane)"

  validation {
    condition     = var.workers >= 0
    error_message = "workers must be >= 0."
  }
}

variable "cilium_mode" {
  type        = bool
  default     = true
  description = "Без default CNI (kindnet) і без kube-proxy — під Cilium eBPF з kube-proxy replacement"
}

variable "http_port" {
  type        = number
  default     = 80
  description = "Host-порт, прокинутий на 80 control-plane ноди (ingress через hostNetwork)"
}

variable "https_port" {
  type        = number
  default     = 443
  description = "Host-порт, прокинутий на 443 control-plane ноди"
}

variable "api_port" {
  type        = number
  default     = 0
  description = "Host-порт Kubernetes API на 127.0.0.1 (0 = випадковий)"
}

variable "pod_subnet" {
  type        = string
  default     = "10.244.0.0/16"
  description = "Pod CIDR (Cilium ipam.mode=kubernetes бере podCIDR нод звідси)"
}

variable "service_subnet" {
  type        = string
  default     = "10.96.0.0/16"
  description = "Service CIDR"
}

variable "allow_remote_docker" {
  type        = bool
  default     = false
  description = "Дозволити створення кластера на НЕ локальному docker endpoint (ssh://, tcp://). Захист від випадкового apply у віддалений docker context"
}
