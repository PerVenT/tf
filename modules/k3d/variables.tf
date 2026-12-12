variable "cluster_name" {
  type        = string
  description = "Cluster name (kube context буде k3d-<cluster_name>)"
}

variable "node_image" {
  type        = string
  default     = ""
  description = "Образ ноди (напр. rancher/k3s:v1.35.5-k3s1). Порожньо = дефолт встановленого k3d"
}

variable "workers" {
  type        = number
  default     = 2
  description = "Кількість agent-нод (крім 1 server)"

  validation {
    condition     = var.workers >= 0
    error_message = "workers must be >= 0."
  }
}

variable "cilium_mode" {
  type        = bool
  default     = true
  description = "Без flannel / network-policy / kube-proxy — під Cilium eBPF з kube-proxy replacement"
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

variable "disable_components" {
  type        = list(string)
  default     = ["traefik", "servicelb"]
  description = "Вбудовані компоненти k3s, які вимикаємо (Envoy Gateway + Cilium їх замінюють)"
}

variable "node_memory" {
  type        = string
  default     = ""
  description = "Ліміт RAM на ноду (напр. 2g). Порожньо = без ліміту (тільки k3d, kind так не вміє)"
}


# --- Локальні порти (Docker Engine у WSL, unix:///var/run/docker.sock) ---
variable "listen_address" {
  type        = string
  default     = "127.0.0.1"
  description = "Адреса, на якій публікуються порти 80/443 (і API, якщо api_listen_address порожній). 127.0.0.1 — лише з цієї машини"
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

# --- API: доступ з LAN і OIDC ---
variable "api_listen_address" {
  type        = string
  default     = ""
  description = "Адреса, на якій публікується Kubernetes API. Порожньо = listen_address. 0.0.0.0 — доступ з LAN (endpoint для TF лишається 127.0.0.1)"
}

variable "api_extra_sans" {
  type        = list(string)
  default     = []
  description = "Додаткові SAN сертифіката apiserver (напр. LAN-IP машини), щоб kubectl з мережі довіряв API"
}

variable "apiserver_auth_config_path" {
  type        = string
  default     = ""
  description = "Абсолютний шлях на хості до готового AuthenticationConfiguration (apiserver.config.k8s.io/v1) для OIDC у kube-apiserver. Модуль лише монтує файл; зміна вмісту = перестворення кластера. Порожньо = без OIDC"

  validation {
    condition     = var.apiserver_auth_config_path == "" || startswith(var.apiserver_auth_config_path, "/")
    error_message = "apiserver_auth_config_path: потрібен абсолютний шлях."
  }
}
