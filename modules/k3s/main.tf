locals {
  server_node = one([for n in var.nodes : n if n.role == "server"])
  agent_nodes = { for n in var.nodes : n.name => n if n.role == "agent" }

  disable_flags = join(" ", [for c in var.disable_components : "--disable=${c}"])
  cilium_flags  = var.cilium_mode ? "--flannel-backend=none --disable-network-policy --disable-kube-proxy" : ""
  oidc_flags = var.oidc_issuer_url != "" ? join(" ", [
    "--kube-apiserver-arg=oidc-issuer-url=${var.oidc_issuer_url}",
    "--kube-apiserver-arg=oidc-client-id=${var.oidc_client_id}",
    "--kube-apiserver-arg=oidc-username-claim=preferred_username",
    "--kube-apiserver-arg=oidc-groups-claim=groups",
    "--kube-apiserver-arg=oidc-groups-prefix=oidc:",
  ]) : ""
  tls_sans      = distinct([local.server_node.public_ip, local.server_node.private_ip])
  tls_san_flags = join(" ", [for ip in local.tls_sans : "--tls-san=${ip}"])
  k3s_env       = var.k3s_version != "" ? "INSTALL_K3S_VERSION=\"${var.k3s_version}\"" : "INSTALL_K3S_CHANNEL=\"${var.k3s_channel}\""
}

resource "random_password" "k3s_token" {
  length  = 48
  special = false
}

resource "ssh_resource" "server" {
  host        = local.server_node.public_ip
  user        = var.ssh_user
  agent       = var.ssh_use_agent
  private_key = var.ssh_use_agent ? null : var.ssh_private_key
  timeout     = "5m"

  commands = [
    <<-EOT
      set -euo pipefail
      SUDO=""; [ "$(id -u)" -ne 0 ] && SUDO="sudo"

      if ! command -v curl >/dev/null 2>&1; then
        $SUDO apt-get update -qq && $SUDO apt-get install -y -qq curl
      fi

      curl -sfL https://get.k3s.io | \
        ${local.k3s_env} \
        K3S_TOKEN="${random_password.k3s_token.result}" \
        $SUDO sh -s - server \
          --node-name="${local.server_node.name}" \
          --node-ip="${local.server_node.private_ip}" \
          --node-external-ip="${local.server_node.public_ip}" \
          --advertise-address="${local.server_node.private_ip}" \
          ${local.tls_san_flags} \
          ${local.cilium_flags} \
          ${local.oidc_flags} \
          ${local.disable_flags} \
          --write-kubeconfig-mode=644

      for i in $(seq 1 30); do
        $SUDO test -s /etc/rancher/k3s/k3s.yaml && break
        sleep 2
      done
    EOT
  ]
}

resource "ssh_resource" "kubeconfig" {
  depends_on = [ssh_resource.server]

  host        = local.server_node.public_ip
  user        = var.ssh_user
  agent       = var.ssh_use_agent
  private_key = var.ssh_use_agent ? null : var.ssh_private_key
  timeout     = "2m"

  commands = [
    "cat /etc/rancher/k3s/k3s.yaml"
  ]
}

resource "ssh_resource" "agents" {
  for_each   = local.agent_nodes
  depends_on = [ssh_resource.server]

  host        = each.value.public_ip
  user        = var.ssh_user
  agent       = var.ssh_use_agent
  private_key = var.ssh_use_agent ? null : var.ssh_private_key
  timeout     = "5m"

  commands = [
    <<-EOT
      set -euo pipefail
      SUDO=""; [ "$(id -u)" -ne 0 ] && SUDO="sudo"

      if ! command -v curl >/dev/null 2>&1; then
        $SUDO apt-get update -qq && $SUDO apt-get install -y -qq curl
      fi

      curl -sfL https://get.k3s.io | \
        ${local.k3s_env} \
        K3S_URL="https://${local.server_node.private_ip}:6443" \
        K3S_TOKEN="${random_password.k3s_token.result}" \
        $SUDO sh -s - agent \
          --node-name="${each.value.name}" \
          --node-ip="${each.value.private_ip}" \
          --node-external-ip="${each.value.public_ip}"
    EOT
  ]
}

locals {
  kubeconfig_raw    = replace(ssh_resource.kubeconfig.result, "https://127.0.0.1:6443", "https://${local.server_node.public_ip}:6443")
  kubeconfig_parsed = yamldecode(local.kubeconfig_raw)
}
