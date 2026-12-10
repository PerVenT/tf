#!/usr/bin/env bash
# data "external": повертає {"endpoint": "<docker host>"} поточного docker CLI
# (DOCKER_HOST має пріоритет над активним docker context — так само, як у kind/k3d)
set -euo pipefail
cat >/dev/null # stdin від TF не потрібен
ep="${DOCKER_HOST:-$(docker context inspect --format '{{.Endpoints.docker.Host}}' 2>/dev/null || echo unknown)}"
jq -n --arg ep "$ep" '{endpoint: $ep}'
