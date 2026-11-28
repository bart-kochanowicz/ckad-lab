#!/usr/bin/env bash
# setup - prepares the cluster state for the task
. "${CKAD_ROOT:-$(git -C "$(dirname "$0")" rev-parse --show-toplevel)}/scripts/lib.sh"

N=ex-5-01
ns_fresh $N
kubectl -n $N create deployment api --image=hashicorp/http-echo:1.0 --replicas=2 -- /http-echo -text=api-ok -listen=:5678 >/dev/null
wait_deploy $N api
