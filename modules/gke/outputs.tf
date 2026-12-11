output "name" {
  value = google_container_cluster.this.name
}

output "endpoint" {
  value = "https://${google_container_cluster.this.endpoint}"
}

output "ca_certificate" {
  value     = base64decode(google_container_cluster.this.master_auth[0].cluster_ca_certificate)
  sensitive = true
}

output "client_certificate" {
  value     = null
  sensitive = true
}

output "client_key" {
  value     = null
  sensitive = true
}

output "token" {
  description = "Короткоживучий (~1h) access token поточних gcloud credentials"
  value       = data.google_client_config.current.access_token
  sensitive   = true
}

output "api_host" {
  description = "На GKE CNI керований (Dataplane V2), Cilium не ставимо — поле лише для сумісності контракту"
  value       = google_container_cluster.this.endpoint
}

output "api_port" {
  value = 443
}

output "kubeconfig" {
  description = "Kubeconfig зі статичним token — протухає разом із token; для щоденної роботи використовуй gcloud get-credentials"
  sensitive   = true
  value = yamlencode({
    apiVersion      = "v1"
    kind            = "Config"
    current-context = google_container_cluster.this.name
    clusters = [{
      name = google_container_cluster.this.name
      cluster = {
        server                     = "https://${google_container_cluster.this.endpoint}"
        certificate-authority-data = google_container_cluster.this.master_auth[0].cluster_ca_certificate
      }
    }]
    users = [{
      name = google_container_cluster.this.name
      user = { token = data.google_client_config.current.access_token }
    }]
    contexts = [{
      name    = google_container_cluster.this.name
      context = { cluster = google_container_cluster.this.name, user = google_container_cluster.this.name }
    }]
  })
}

output "cni_values" {
  description = "Distro-специфічні Helm overrides для CNI (Cilium), які підмішує platform-bootstrap"
  value       = {}
}
