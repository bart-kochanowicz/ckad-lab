#!/usr/bin/env bash
# setup - prepares the cluster state for the task
. "${CKAD_ROOT:-$(git -C "$(dirname "$0")" rev-parse --show-toplevel)}/scripts/lib.sh"

ns_fresh ex-4-05
kubectl -n ex-4-05 create deployment secure-app --image=nginxinc/nginx-unprivileged:1.27-alpine --port=8080 >/dev/null
wait_deploy ex-4-05 secure-app
