variable "cluster_name" {
  type        = string
  description = "Cluster name prefix for Hetzner resources"
}

variable "location" {
  type        = string
  default     = "fsn1"
  description = "Hetzner datacenter location (fsn1, nbg1, hel1, ash, hil)"
}

variable "server_type" {
  type        = string
  default     = "cx22"
  description = "Hetzner server type for control-plane node(s)"
}

variable "agent_type" {
  type        = string
  default     = "cx22"
  description = "Hetzner server type for worker agent node(s)"
}

variable "agent_count" {
  type        = number
  default     = 0
  description = "Number of additional worker agent nodes (0 = single-node control-plane+worker)"
}

variable "image" {
  type        = string
  default     = "debian-13"
  description = "OS image for Hetzner servers"
}

variable "ssh_public_key" {
  type        = string
  description = "SSH public key content to inject into nodes"
}

variable "ssh_user" {
  type        = string
  default     = "root"
  description = "SSH username for provisioning"
}

variable "allowed_ssh_cidrs" {
  type        = list(string)
  default     = ["0.0.0.0/0", "::/0"]
  description = "CIDRs allowed to access SSH (22) and Kubernetes API (6443)"
}

variable "network_cidr" {
  type        = string
  default     = "10.10.0.0/16"
  description = "Private network CIDR for inter-node traffic"
}

variable "subnet_cidr" {
  type        = string
  default     = "10.10.1.0/24"
  description = "Private subnet CIDR"
}

variable "network_zone" {
  type        = string
  default     = "eu-central"
  description = "Hetzner private network zone (eu-central, us-east, us-west)"
}
