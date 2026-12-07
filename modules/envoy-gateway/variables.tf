variable "chart_version" {
  type        = string
  default     = "v1.10.0"
  description = "Envoy Gateway OCI Helm chart version"
}

variable "namespace" {
  type        = string
  default     = "envoy-gateway-system"
  description = "Namespace for Envoy Gateway controller"
}
