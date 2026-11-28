#!/usr/bin/env bash
# setup - prepares the cluster state for the task
. "${CKAD_ROOT:-$(git -C "$(dirname "$0")" rev-parse --show-toplevel)}/scripts/lib.sh"

N=ex-2-05
helm uninstall frontend legacy -n $N >/dev/null 2>&1
ns_fresh $N
helm repo add podinfo https://stefanprodan.github.io/podinfo >/dev/null 2>&1
helm repo update podinfo >/dev/null 2>&1
helm install frontend podinfo/podinfo --version 6.7.0 -n $N >/dev/null
helm install legacy podinfo/podinfo --version 6.7.0 -n $N --set replicaCount=1 >/dev/null
