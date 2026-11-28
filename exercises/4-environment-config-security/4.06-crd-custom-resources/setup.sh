#!/usr/bin/env bash
# setup - prepares the cluster state for the task
. "${CKAD_ROOT:-$(git -C "$(dirname "$0")" rev-parse --show-toplevel)}/scripts/lib.sh"

kubectl delete crd websites.web.ckad.io --ignore-not-found >/dev/null
ns_fresh ex-4-06
kubectl apply -f "$EX_DIR/files/backup-crd.yaml" >/dev/null
kubectl wait --for=condition=Established crd/backups.stable.ckad.io --timeout=30s >/dev/null
