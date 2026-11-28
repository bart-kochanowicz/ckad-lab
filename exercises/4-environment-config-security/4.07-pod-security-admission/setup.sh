#!/usr/bin/env bash
# setup - prepares the cluster state for the task
. "${CKAD_ROOT:-$(git -C "$(dirname "$0")" rev-parse --show-toplevel)}/scripts/lib.sh"

ns_fresh ex-4-07
kubectl -n ex-4-07 create deployment legacy --image=nginxinc/nginx-unprivileged:1.27-alpine --replicas=2 >/dev/null
wait_deploy ex-4-07 legacy
