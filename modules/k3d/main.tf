locals {
  k3s_args = concat(
    [for c in var.disable_components : "--disable=${c}@server:*"],
    [
      "--cluster-cidr=${var.pod_subnet}@server:*",
      "--service-cidr=${var.service_subnet}@server:*",
    ],
    var.cilium_mode ? [
      "--flannel-backend=none@server:*",
      "--disable-network-policy@server:*",
      "--disable-kube-proxy@server:*",
    ] : []
  )

  create_cmd = join(" ", compact(concat(
    [
      "k3d cluster create ${var.cluster_name}",
      "--servers 1 --agents ${var.agents}",
      "--api-port 127.0.0.1:${var.api_port}",
      "--port '127.0.0.1:${var.http_port}:80@loadbalancer'",
      "--port '127.0.0.1:${var.https_port}:443@loadbalancer'",
      "--kubeconfig-update-default --kubeconfig-switch-context=false",
      "--wait --timeout 300s",
      var.k3s_image != "" ? "--image ${var.k3s_image}" : "",
      var.node_memory != "" ? "--servers-memory ${var.node_memory} --agents-memory ${var.node_memory}" : "",
    ],
    [for a in local.k3s_args : "--k3s-arg '${a}'"]
  )))
}

# k3d не має стабільного TF-провайдера → керуємо CLI. Будь-яка зміна параметрів = перестворення кластера.
resource "terraform_data" "cluster" {
  input            = { name = var.cluster_name }
  triggers_replace = [local.create_cmd]

  lifecycle {
    precondition {
      condition     = var.allow_remote_docker || local.docker_is_local
      error_message = "Docker endpoint '${local.docker_endpoint}' не локальний. Перемкнись: `docker context use default` (або export DOCKER_HOST=unix:///var/run/docker.sock), або явно задай allow_remote_docker = true."
    }
  }

  provisioner "local-exec" {
    interpreter = ["bash", "-c"]
    command     = <<-EOT
      set -euo pipefail
      ${local.create_cmd}
      %{if var.cilium_mode}bash ${path.module}/bpf-mounts.sh ${var.cluster_name}%{endif}
    EOT
  }

  provisioner "local-exec" {
    when    = destroy
    command = "k3d cluster delete ${self.input.name}"
  }
}

# Kubeconfig читаємо щоразу з живого кластера (без файлів на диску).
# Якщо кластер видалили поза TF — plan впаде тут: зроби `tofu state rm` або `tofu apply -replace`.
data "external" "kubeconfig" {
  depends_on = [terraform_data.cluster]
  program    = ["bash", "${path.module}/kubeconfig.sh"]
  query      = { cluster = var.cluster_name }
}

locals {
  kubeconfig_raw    = replace(data.external.kubeconfig.result.kubeconfig, "https://0.0.0.0:", "https://127.0.0.1:")
  kubeconfig_parsed = yamldecode(local.kubeconfig_raw)
}
