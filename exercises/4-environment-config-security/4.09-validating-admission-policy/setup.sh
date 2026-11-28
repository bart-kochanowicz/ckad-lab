#!/usr/bin/env bash
# setup - prepares the cluster state for the task
. "${CKAD_ROOT:-$(git -C "$(dirname "$0")" rev-parse --show-toplevel)}/scripts/lib.sh"

kubectl delete validatingadmissionpolicybinding max-replicas-binding --ignore-not-found >/dev/null
kubectl delete validatingadmissionpolicy max-replicas --ignore-not-found >/dev/null
ns_fresh ex-4-09
