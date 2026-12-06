resource "google_container_cluster" "this" {
  name                = var.cluster_name
  location            = var.location
  initial_node_count  = 0
  deletion_protection = var.deletion_protection
  workload_identity_config {
    workload_pool = "${var.project_id}.svc.id.goog"
  }
}

resource "google_container_node_pool" "this" {
  name       = var.pool_name
  project    = google_container_cluster.this.project
  cluster    = google_container_cluster.this.name
  location   = google_container_cluster.this.location
  node_count = var.node_count

  node_config {
    machine_type = var.machine_type
    disk_size_gb = var.disk_size_gb

    workload_metadata_config {
      mode = "GKE_METADATA"
    }
  }
}

data "google_client_config" "current" {}