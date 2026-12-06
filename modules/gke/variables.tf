variable "project_id" {
  type        = string
  description = "Cloud project ID"
}

variable "location" {
  type        = string
  description = "Cluster region or zone"
}

variable "cluster_name" {
  type        = string
  description = "Kubernetes cluster name"
}

variable "pool_name" {
  type        = string
  default     = "main"
  description = "Default worker node pool name"
}

variable "machine_type" {
  type        = string
  description = "Worker node machine type"
}

variable "node_count" {
  type        = number
  description = "Number of worker nodes"
}

variable "disk_size_gb" {
  type        = number
  default     = 30
  description = "Boot disk size per node (GB)"
}

variable "deletion_protection" {
  type        = bool
  default     = false
  description = "Protect GKE cluster from accidental deletion (set true in prod)"
}
