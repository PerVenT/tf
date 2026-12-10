variable "cluster_name" {
  type        = string
  description = "Cluster name prefix for Hyper-V VMs"
}

variable "switch_name" {
  type        = string
  description = "Existing Hyper-V Virtual Switch name (External or Internal)"
}

variable "vlan_id" {
  type        = number
  default     = null
  description = "Optional VLAN ID in Access mode (null = untagged / native VLAN)"
}

variable "base_vhdx_path" {
  type        = string
  description = "Path on the Hyper-V host to the base cloud-image VHDX (e.g. Debian 13 genericcloud)"
}

variable "vm_storage_dir" {
  type        = string
  description = "Directory on the Hyper-V host where per-VM VHDX disks will be created"
}

variable "nodes" {
  type = list(object({
    name          = string
    ip            = string
    role          = string # "server" | "agent"
    cpus          = optional(number, 2)
    memory_mb     = optional(number, 2048)
    disk_size_gb  = optional(number, 30)
    mac_address   = optional(string, "")
    seed_iso_path = optional(string, "")
  }))
  description = "List of Hyper-V VMs to provision (1 server + 0..N agents)"

  validation {
    condition     = length([for n in var.nodes : n if n.role == "server"]) == 1
    error_message = "var.nodes must contain exactly one node with role == \"server\"."
  }
}

variable "ssh_user" {
  type        = string
  default     = "debian"
  description = "SSH username configured via cloud-init on the VMs"
}
