#!/usr/bin/env bash
# setup - prepares the cluster state for the task
. "${CKAD_ROOT:-$(git -C "$(dirname "$0")" rev-parse --show-toplevel)}/scripts/lib.sh"

kubectl delete pv ex105-pv --ignore-not-found >/dev/null
ns_fresh ex-1-05
