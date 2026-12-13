#!/usr/bin/env bash
# Cilium у k3d: ноди — це контейнери, тому bpffs треба змонтувати всередині кожної ноди як shared,
# інакше cilium-agent не стартує. cgroup v2 Cilium бере з /sys/fs/cgroup ноди (див. cni_values в outputs.tf).
# DNS подів: k3d прописує вузлам nameserver = шлюз мережі (172.x.0.1) і DNAT цих запитів у резолвер Docker
# 127.0.0.11. Для пакетів з адресою пода ядро відкидає DNAT на loopback, поки route_localnet=0 → CoreDNS без
# upstream. Вмикаємо route_localnet=1 (так само робить kind у своєму entrypoint).
# Ідемпотентний. Після `k3d cluster stop/start` запусти повторно:
#   DOCKER_HOST=unix:///var/run/docker.sock bash bpf-mounts.sh <cluster_name>
set -euo pipefail
cluster="${1:?usage: $0 <cluster_name>}"

nodes=$(docker ps --format '{{.Names}}' \
  --filter "label=k3d.cluster=${cluster}" \
  --filter "label=k3d.role" | grep -Ev -- '-(serverlb|tools)$' || true)
[ -n "$nodes" ] || { echo "no k3d nodes for cluster '${cluster}'" >&2; exit 1; }

for n in $nodes; do
  echo "bpffs mount + route_localnet → $n"
  docker exec "$n" sh -c '
    grep -q " /sys/fs/bpf bpf " /proc/mounts || mount bpffs /sys/fs/bpf -t bpf
    mount --make-shared /sys/fs/bpf
    sysctl -qw net.ipv4.conf.all.route_localnet=1
  '
done
