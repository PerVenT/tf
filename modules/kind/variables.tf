variable "cluster_name" {
  type        = string
  description = "Cluster name (kube context буде kind-<cluster_name>)"
}

variable "node_image" {
  type        = string
  default     = ""
  description = "Образ ноди (напр. kindest/node:v1.35.0). Порожньо = дефолт встановленої версії kind"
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


# --- Локальні порти (Docker Engine у WSL, unix:///var/run/docker.sock) ---
variable "listen_address" {
  type        = string
  default     = "127.0.0.1"
  description = "Адреса, на якій публікуються API і порти 80/443 (127.0.0.1 — лише з цієї машини)"
}

variable "api_port" {
  type        = number
  default     = 6443
  description = "Порт Kubernetes API на listen_address"
}

variable "http_port" {
  type        = number
  default     = 80
  description = "Порт на listen_address → 80 ingress"
}

variable "https_port" {
  type        = number
  default     = 443
  description = "Порт на listen_address → 443 ingress"
}
