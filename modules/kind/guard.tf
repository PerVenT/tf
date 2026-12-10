# Запобіжник: kind/k3d створюють ноди там, куди дивиться docker CLI (DOCKER_HOST або активний context).
# Якщо це ssh://prod… — кластер зʼявиться на віддаленому хості, а API на 127.0.0.1 буде недоступний.
data "external" "docker_endpoint" {
  program = ["bash", "${path.module}/docker-endpoint.sh"]
}

locals {
  docker_endpoint = data.external.docker_endpoint.result.endpoint
  docker_is_local = startswith(local.docker_endpoint, "unix://") || startswith(local.docker_endpoint, "npipe://")
}
