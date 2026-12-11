#!/usr/bin/env bash
# data "external": stdin = {"cluster": "...", "docker_host": "..."}, stdout = {"kubeconfig": "<yaml>"}
set -euo pipefail
q=$(cat)
export DOCKER_HOST=$(jq -r .docker_host <<<"$q")
k3d kubeconfig get "$(jq -r .cluster <<<"$q")" | jq -Rs '{kubeconfig: .}'
