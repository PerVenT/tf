variable "cluster_name" {
  type        = string
  description = "Cluster name"
}

variable "k3s_channel" {
  type        = string
  default     = "stable"
  description = "k3s release channel (stable, latest, v1.36, v1.37). Ignored if k3s_version is set."
}

variable "k3s_version" {
  type        = string
  default     = ""
  description = "Optional exact k3s release tag (e.g. v1.36.x+k3s1). Leave empty to track k3s_channel."
}

variable "nodes" {
  type = list(object({
    name       = string
    public_ip  = string
    private_ip = string
    role       = string # "server" | "agent"
  }))
  description = "Compute Contract: list of nodes (must contain exactly 1 server + 0..N agents)"

  validation {
    condition     = length([for n in var.nodes : n if n.role == "server"]) == 1
    error_message = "var.nodes must contain exactly one node with role == \"server\"."
  }
}

variable "ssh_user" {
  type        = string
  default     = "root"
  description = "SSH user with sudo or root privileges"
}

variable "ssh_use_agent" {
  type        = bool
  default     = true
  description = "Authenticate via local ssh-agent (SSH_AUTH_SOCK) without private key files on disk"
}

variable "ssh_private_key" {
  type        = string
  default     = ""
  sensitive   = true
  description = "Optional SSH private key PEM (used only when ssh_use_agent = false, e.g. in CI)"
}

variable "disable_components" {
  type        = list(string)
  default     = ["traefik", "servicelb"]
  description = "k3s packaged components to disable (Envoy Gateway + Cilium replace traefik/servicelb)"
}

variable "cilium_mode" {
  type        = bool
  default     = true
  description = "Prepare k3s for Cilium eBPF (--flannel-backend=none --disable-network-policy --disable-kube-proxy)"
}

variable "oidc_issuer_url" {
  type        = string
  default     = ""
  description = "Optional OIDC issuer URL (e.g. https://auth.example.com) for kube-apiserver JWT auth"
}

variable "oidc_client_id" {
  type        = string
  default     = ""
  description = "OIDC client ID (audience) configured on kube-apiserver; required when oidc_issuer_url is set"

  validation {
    condition     = var.oidc_issuer_url == "" || var.oidc_client_id != ""
    error_message = "oidc_client_id is required when oidc_issuer_url is set."
  }
}
