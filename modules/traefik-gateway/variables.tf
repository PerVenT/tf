variable "chart_version" {
  type        = string
  default     = "43.2.0"
  description = "Traefik Helm chart version (чарт не постачає Gateway API CRDs — їх треба встановити заздалегідь)"
}

variable "namespace" {
  type        = string
  default     = "traefik"
  description = "Namespace for Traefik Gateway controller"
}

variable "service_type" {
  type        = string
  default     = "LoadBalancer"
  description = "Kubernetes Service type for Traefik (LoadBalancer | ClusterIP | NodePort)"
}

variable "host_network" {
  type        = bool
  default     = false
  description = "Bind Traefik directly to node ports 80/443 (useful on single-node Hetzner without cloud LB)"
}

variable "gateway_class_name" {
  type        = string
  default     = "traefik"
  description = "GatewayClass name managed by Traefik"
}
