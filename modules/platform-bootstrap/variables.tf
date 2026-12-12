# Приймає будь-який модуль, що віддає Cluster Contract (k3s / k3d / kind / gke).
# Зайві атрибути (endpoint, сертифікати…) відкидаються — провайдери налаштовує root-модуль.
variable "cluster" {
  type = object({
    name       = string
    api_host   = string
    api_port   = number
    cni_values = optional(any, {})
  })
  description = "Cluster Contract (достатньо передати module.<distro> цілком)"
}

variable "cni" {
  type = object({
    enabled                  = optional(bool, true) # false для GKE (Dataplane V2)
    chart_version            = optional(string, "1.20.5")
    ipam_mode                = optional(string, "kubernetes")
    operator_replicas        = optional(number, 1)
    hubble_enabled           = optional(bool, true)
    l2_announcements_enabled = optional(bool, false)
    extra_values             = optional(any, {})
  })
  default     = {}
  description = "Layer 2a: Cilium eBPF"
}

variable "gateway" {
  type = object({
    enabled       = optional(bool, true)
    chart_version = optional(string, "v1.10.1")
    namespace     = optional(string, "envoy-gateway-system")
  })
  default     = {}
  description = "Layer 2b: Envoy Gateway (разом із Gateway API CRDs)"
}

variable "git" {
  type = object({
    # none           — публічний репо по HTTPS, без кредів (локалка, без GITHUB_TOKEN)
    # ssh-deploy-key — модуль git-github створює deploy key (потрібен GITHUB_TOKEN)
    auth = optional(string, "none")

    url  = optional(string, "") # для auth=none (https://github.com/<owner>/<repo>)
    ref  = optional(string, "refs/heads/develop")
    path = string

    # тільки для auth=ssh-deploy-key
    owner                = optional(string, "")
    repository           = optional(string, "")
    create_repository    = optional(bool, false)
    deploy_key_read_only = optional(bool, true)
  })
  description = "Layer 2c: джерело GitOps"

  validation {
    condition     = contains(["none", "ssh-deploy-key"], var.git.auth)
    error_message = "git.auth must be none or ssh-deploy-key."
  }
  validation {
    condition     = var.git.auth != "none" || var.git.url != ""
    error_message = "git.url is required when git.auth = none."
  }
  validation {
    condition     = var.git.auth != "ssh-deploy-key" || (var.git.owner != "" && var.git.repository != "")
    error_message = "git.owner and git.repository are required when git.auth = ssh-deploy-key."
  }
}

variable "flux" {
  type = object({
    enabled          = optional(bool, true)
    namespace        = optional(string, "flux-system")
    operator_version = optional(string, "0.65.0")
    instance_version = optional(string, "0.65.0")
    flux_version     = optional(string, "2.x")
    cluster_type     = optional(string, "kubernetes")
    cluster_vars     = optional(map(string), {})
  })
  default     = {}
  description = "Layer 2d: Flux Operator + FluxInstance (cluster_vars → ConfigMap flux-system/cluster-vars)"
}
