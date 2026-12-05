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

output "token" {
  value     = data.google_client_config.current.access_token
  sensitive = true
}

output node_ip {
  value = [for node in data.google_compute_instance.nodes : node.network_interface[0].access_config[0].nat_ip]
}