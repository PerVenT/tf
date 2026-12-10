#!/usr/bin/env bash
# data "external": stdin = {"cluster": "..."}, stdout = {"kubeconfig": "<yaml>"}
set -euo pipefail
cluster=$(jq -r .cluster)
k3d kubeconfig get "$cluster" | jq -Rs '{kubeconfig: .}'
