#!/usr/bin/env bash
# setup - prepares the cluster state for the task
. "${CKAD_ROOT:-$(git -C "$(dirname "$0")" rev-parse --show-toplevel)}/scripts/lib.sh"

N=s05-migrate
kubectl delete crd archives.storage.ckad.io --ignore-not-found >/dev/null
ns_fresh $N
kubectl apply -f "$EX_DIR/files/archive-crd.yaml" >/dev/null
kubectl wait --for=condition=Established crd/archives.storage.ckad.io --timeout=30s >/dev/null
A="$(answers_dir S05)"
cp -R "$EX_DIR/files/repo" "$A/"
