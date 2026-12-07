# Universal Compute Contract consumed by modules/k3s
output "nodes" {
  description = "List of provisioned nodes matching the Compute Contract"
  value = concat(
    [
      {
        name       = hcloud_server.server.name
        public_ip  = hcloud_server.server.ipv4_address
        private_ip = one(hcloud_server.server.network[*].ip)
        role       = "server"
      }
    ],
    [
      for s in hcloud_server.agent : {
        name       = s.name
        public_ip  = s.ipv4_address
        private_ip = one(s.network[*].ip)
        role       = "agent"
      }
    ]
  )
}

output "ssh_user" {
  description = "SSH username for provisioned nodes"
  value       = var.ssh_user
}

output "network_id" {
  description = "Hetzner private network ID (optional, for hcloud CCM)"
  value       = hcloud_network.this.id
}
