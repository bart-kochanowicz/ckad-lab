#!/usr/bin/env bash
# setup - prepares the cluster state for the task
. "${CKAD_ROOT:-$(git -C "$(dirname "$0")" rev-parse --show-toplevel)}/scripts/lib.sh"

ns_fresh ex-4-02
kubectl -n ex-4-02 create secret generic legacy-token --from-literal=token=ckad-rocks-2026 >/dev/null
