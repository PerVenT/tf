#!/usr/bin/env bash
# Cilium у k3d: ноди — це контейнери, тому bpffs треба змонтувати всередині кожної ноди як shared,
# інакше cilium-agent не стартує. cgroup v2 Cilium бере з /sys/fs/cgroup ноди (див. cni_values в outputs.tf).
# Ідемпотентний. Після `k3d cluster stop/start` запусти повторно:
#   DOCKER_HOST=unix:///var/run/docker.sock bash bpf-mounts.sh <cluster_name>
set -euo pipefail
cluster="${1:?usage: $0 <cluster_name>}"

nodes=$(docker ps --format '{{.Names}}' \
  --filter "label=k3d.cluster=${cluster}" \
  --filter "label=k3d.role" | grep -Ev -- '-(serverlb|tools)$' || true)
[ -n "$nodes" ] || { echo "no k3d nodes for cluster '${cluster}'" >&2; exit 1; }

for n in $nodes; do
  echo "bpffs mount → $n"
  docker exec "$n" sh -c '
    grep -q " /sys/fs/bpf bpf " /proc/mounts || mount bpffs /sys/fs/bpf -t bpf
    mount --make-shared /sys/fs/bpf
  '
done
