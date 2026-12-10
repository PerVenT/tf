#!/usr/bin/env bash
# Cilium у k3d: ноди — це контейнери, тому bpffs і cgroup v2 треба змонтувати
# всередині кожної ноди як shared, інакше cilium-agent не стартує.
# Ідемпотентний. Після `k3d cluster stop/start` запусти повторно:
#   bash bpf-mounts.sh <cluster_name>
set -euo pipefail
cluster="${1:?usage: $0 <cluster_name>}"

nodes=$(docker ps --format '{{.Names}}' \
  --filter "label=k3d.cluster=${cluster}" \
  --filter "label=k3d.role" | grep -Ev -- '-(serverlb|tools)$' || true)
[ -n "$nodes" ] || { echo "no k3d nodes for cluster '${cluster}'" >&2; exit 1; }

for n in $nodes; do
  echo "bpf/cgroup mounts → $n"
  docker exec "$n" sh -c '
    grep -q " /sys/fs/bpf bpf " /proc/mounts || mount bpffs /sys/fs/bpf -t bpf
    mount --make-shared /sys/fs/bpf
    mkdir -p /run/cilium/cgroupv2
    grep -q " /run/cilium/cgroupv2 cgroup2 " /proc/mounts || mount -t cgroup2 none /run/cilium/cgroupv2
    mount --make-shared /run/cilium/cgroupv2
  '
done
