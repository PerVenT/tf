variable "project_id" {
  description = "GCP project ID для Cloud KMS і Service Account"
  type        = string
}

variable "location" {
  description = "Локація KeyRing (напр. global, europe-central2, us-central1)"
  type        = string
  default     = "global"
}

variable "keyring_name" {
  description = "Ім'я KMS KeyRing (у GCP не видаляється після створення)"
  type        = string
  default     = "sops"
}

variable "key_name" {
  description = "Ім'я симетричного CryptoKey для SOPS"
  type        = string
  default     = "sops-key"
}

variable "rotation_period" {
  description = "Період автоматичної ротації версій ключа (за замовчуванням 90 днів)"
  type        = string
  default     = "7776000s"
}

variable "service_account_id" {
  description = "ID GCP Service Account для Flux kustomize-controller (тільки decrypt)"
  type        = string
  default     = "flux-sops-decrypt"
}

variable "enable_api" {
  description = "Увімкнути cloudkms.googleapis.com у проєкті"
  type        = bool
  default     = true
}

variable "gke_workload_identity_enabled" {
  description = "Додати прив'язку GKE Workload Identity для K8s ServiceAccount"
  type        = bool
  default     = false
}

variable "k8s_namespace" {
  description = "Kubernetes namespace для Workload Identity (Flux)"
  type        = string
  default     = "flux-system"
}

variable "k8s_service_account" {
  description = "Kubernetes ServiceAccount для Workload Identity"
  type        = string
  default     = "kustomize-controller"
}
