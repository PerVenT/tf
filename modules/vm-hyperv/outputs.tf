# Universal Compute Contract consumed by modules/k3s (identical to modules/vm-hetzner)
output "nodes" {
  description = "List of provisioned Hyper-V nodes matching the Compute Contract"
  value = [
    for n in var.nodes : {
      name       = "${var.cluster_name}-${n.name}"
      public_ip  = n.ip
      private_ip = n.ip
      role       = n.role
    }
  ]
}

output "ssh_user" {
  description = "SSH username for provisioned nodes"
  value       = var.ssh_user
}
