#!/usr/bin/env bash
# setup - prepares the cluster state for the task
. "${CKAD_ROOT:-$(git -C "$(dirname "$0")" rev-parse --show-toplevel)}/scripts/lib.sh"

ns_fresh ex-2-01
kubectl -n ex-2-01 create deployment web --image=nginx:1.27-alpine --replicas=4 >/dev/null
wait_deploy ex-2-01 web
