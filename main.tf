module "cluster" {
  source = "./modules/gke"

  project_id   = var.GOOGLE_PROJECT
  location     = var.GOOGLE_REGION
  cluster_name = var.GKE_CLUSTER_NAME
  pool_name    = var.GKE_POOL_NAME
  machine_type = var.GKE_MACHINE_TYPE
  node_count   = var.GKE_NUM_NODES
}