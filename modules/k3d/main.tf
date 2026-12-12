locals {
  api_addr = var.api_listen_address != "" ? var.api_listen_address : var.listen_address
  # Адреса для підключення з цієї машини: 0.0.0.0 не є адресою призначення
  api_connect = local.api_addr == "0.0.0.0" ? "127.0.0.1" : local.api_addr

  oidc = var.apiserver_auth_config_path != ""


  # Завжди локальний Docker Engine у WSL — активний docker context (напр. prod) ігнорується
  docker_host = "unix:///var/run/docker.sock"

  k3s_args = concat(
    [for c in var.disable_components : "--disable=${c}@server:*"],
    [
      "--cluster-cidr=${var.pod_subnet}@server:*",
      "--service-cidr=${var.service_subnet}@server:*",
    ],
    [for san in var.api_extra_sans : "--tls-san=${san}@server:*"],
    local.oidc ? [
      "--kube-apiserver-arg=authentication-config=/etc/rancher/k3s/oidc/auth-config.yaml@server:*",
    ] : [],
    var.cilium_mode ? [
      "--flannel-backend=none@server:*",
      "--disable-network-policy@server:*",
      "--disable-kube-proxy@server:*",
    ] : []
  )

  create_cmd = join(" ", compact(concat(
    [
      "k3d cluster create ${var.cluster_name}",
      "--servers 1 --agents ${var.workers}",
      "--api-port ${local.api_addr}:${var.api_port}",
      "--port '${var.listen_address}:${var.http_port}:80@loadbalancer'",
      "--port '${var.listen_address}:${var.https_port}:443@loadbalancer'",
      "--kubeconfig-update-default --kubeconfig-switch-context=false",
      "--wait --timeout 300s",
      var.node_image != "" ? "--image ${var.node_image}" : "",
      var.node_memory != "" ? "--servers-memory ${var.node_memory} --agents-memory ${var.node_memory}" : "",
      local.oidc ? "--volume '${var.apiserver_auth_config_path}:/etc/rancher/k3s/oidc/auth-config.yaml@server:*'" : "",
    ],
    [for a in local.k3s_args : "--k3s-arg '${a}'"]
  )))
}

# k3d не має стабільного TF-провайдера → керуємо CLI. Будь-яка зміна параметрів = перестворення кластера.
# DOCKER_HOST задаємо явно в кожному виклику → активний docker context ні на що не впливає.
resource "terraform_data" "cluster" {
  input = { name = var.cluster_name }
  # зміна вмісту auth-config = перестворення (детерміновано; apiserver і так перечитує файл)
  triggers_replace = [local.create_cmd, local.oidc ? filesha256(var.apiserver_auth_config_path) : ""]

  provisioner "local-exec" {
    interpreter = ["bash", "-c"]
    environment = { DOCKER_HOST = local.docker_host }
    command     = <<-EOT
      set -euo pipefail
      # Якщо попередній create впав на середині, ресурс стає tainted, а destroy-провізіонер
      # для tainted ресурсів не запускається → прибираємо залишок вручну
      k3d cluster delete "${var.cluster_name}" >/dev/null 2>&1 || true
      ${local.create_cmd}
      %{if var.cilium_mode}bash "${path.module}/bpf-mounts.sh" "${var.cluster_name}"%{endif}
    EOT
  }

  provisioner "local-exec" {
    when        = destroy
    environment = { DOCKER_HOST = "unix:///var/run/docker.sock" }
    command     = "k3d cluster delete ${self.input.name}"
  }
}

# Kubeconfig читаємо щоразу з живого кластера.
# Якщо кластер видалили поза TF — plan впаде тут: зроби `tofu apply -replace=...terraform_data.cluster`.
data "external" "kubeconfig" {
  depends_on = [terraform_data.cluster]
  program    = ["bash", "${path.module}/kubeconfig.sh"]
  query = {
    cluster     = var.cluster_name
    docker_host = local.docker_host
  }
}

locals {
  endpoint = "https://${local.api_connect}:${var.api_port}"

  # k3d може підставити в server 0.0.0.0 → нормалізуємо до адреси підключення
  kubeconfig_raw    = replace(data.external.kubeconfig.result.kubeconfig, "https://0.0.0.0:", "https://${local.api_connect}:")
  kubeconfig_parsed = yamldecode(local.kubeconfig_raw)
}

