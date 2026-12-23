variable "namespace" {
  type        = string
  default     = "flux-system"
  description = "Namespace for Flux Operator and FluxInstance"
}

variable "operator_version" {
  type        = string
  default     = "0.65.0"
  description = "Flux Operator OCI Helm chart version"
}

variable "instance_version" {
  type        = string
  default     = "0.65.0"
  description = "Flux Instance OCI Helm chart version"
}

variable "flux_version" {
  type        = string
  default     = "2.x"
  description = "Flux distribution version installed by FluxInstance"
}

variable "git_url" {
  type        = string
  description = "GitOps repository URL (HTTPS or SSH) synced by FluxInstance"
}

variable "git_ref" {
  type        = string
  default     = "refs/heads/develop"
  description = "Git ref (branch or tag) to sync"
}

variable "git_path" {
  type        = string
  default     = "platform/flux/dev"
  description = "Path inside the GitOps repository to reconcile"
}

variable "git_pull_secret" {
  type        = string
  default     = ""
  description = "Optional existing Kubernetes Secret name in flux-system for private Git repo auth"
}

variable "git_ssh_auth_enabled" {
  type        = bool
  default     = false
  description = "Create a Flux SSH pullSecret from git_ssh_private_key (must be statically known at plan time)"
}

variable "git_ssh_private_key" {
  type        = string
  default     = ""
  sensitive   = true
  description = "Optional SSH private key (from modules/git-*) to auto-create the Flux pullSecret"
}

variable "git_ssh_public_key" {
  type        = string
  default     = ""
  description = "Optional SSH public key paired with git_ssh_private_key"
}

variable "git_known_hosts" {
  type        = string
  default     = ""
  description = "SSH known_hosts entry for the Git server (required when git_ssh_private_key is set)"
}

variable "cluster_type" {
  type        = string
  default     = "kubernetes"
  description = "Cluster type reported to FluxInstance (kubernetes, openshift, aws, azure, gcp)"
}

variable "cluster_vars" {
  type        = map(string)
  default     = {}
  description = "Плоскі змінні середовища для Flux: ConfigMap <namespace>/cluster-vars (HelmRelease valuesFrom / Kustomization postBuild.substituteFrom). Порожньо = ConfigMap не створюється"
}

variable "kustomize_patches" {
  type        = list(any)
  default     = []
  description = "Опційні Kustomize-патчі для FluxInstance"
}
