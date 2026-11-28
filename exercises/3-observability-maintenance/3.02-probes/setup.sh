#!/usr/bin/env bash
# setup - prepares the cluster state for the task
. "${CKAD_ROOT:-$(git -C "$(dirname "$0")" rev-parse --show-toplevel)}/scripts/lib.sh"

ns_fresh ex-3-02
kubectl -n ex-3-02 create deployment podinfo --image=ghcr.io/stefanprodan/podinfo:6.7.1 --replicas=2 --port=9898 >/dev/null
wait_deploy ex-3-02 podinfo
