variable "project_id" {
  description = "GCP project ID для Secret Manager і GKE Workload Identity"
  type        = string
}

variable "secret_ids" {
  description = "Список імен секретів у GCP Secret Manager (створюються лише контейнери; версії зі значеннями додаються поза TF через gcloud)"
  type        = set(string)
  default     = ["kbot-tele-token", "kbot-session-enc-key"]
}

variable "service_account_id" {
  description = "ID GCP Service Account для External Secrets Operator"
  type        = string
  default     = "eso-secret-reader"
}

variable "k8s_namespace" {
  description = "Kubernetes namespace, де працює External Secrets Operator"
  type        = string
  default     = "external-secrets"
}

variable "k8s_service_account" {
  description = "Kubernetes ServiceAccount External Secrets Operator для GKE Workload Identity"
  type        = string
  default     = "external-secrets"
}

variable "enable_api" {
  description = "Увімкнути secretmanager.googleapis.com у проєкті"
  type        = bool
  default     = true
}
