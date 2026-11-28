#!/usr/bin/env bash
# setup - prepares the cluster state for the task
. "${CKAD_ROOT:-$(git -C "$(dirname "$0")" rev-parse --show-toplevel)}/scripts/lib.sh"

ns_fresh ex-4-03
kubectl -n ex-4-03 apply -f - >/dev/null <<'EOF'
apiVersion: v1
kind: ResourceQuota
metadata:
  name: compute-quota
spec:
  hard:
    pods: "5"
    requests.cpu: "1"
    requests.memory: 1Gi
    limits.cpu: "2"
    limits.memory: 2Gi
EOF
