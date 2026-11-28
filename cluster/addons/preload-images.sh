#!/usr/bin/env bash
# Pulls the images used by the tasks and loads them onto the kind nodes (faster, no Docker Hub rate limits).
set -uo pipefail
. "$(dirname "$0")/../../scripts/env.sh"
IMAGES="busybox:1.36 nginx:1.27-alpine nginx:1.28-alpine hashicorp/http-echo:1.0 ghcr.io/stefanprodan/podinfo:6.7.1 ghcr.io/stefanprodan/podinfo:6.7.0 nginxinc/nginx-unprivileged:1.27-alpine"
for img in $IMAGES; do
  echo "▶ $img"
  if docker pull -q "$img" >/dev/null; then
    kind load docker-image "$img" --name "$CKAD_CLUSTER" >/dev/null 2>&1 || echo "  ⚠️  could not load $img into kind"
  else
    echo "  ⚠️  could not pull $img (the cluster will pull it on first use)"
  fi
done
