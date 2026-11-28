#!/usr/bin/env bash
# solution - reference solution (ckad solution / ckad solve)
. "${CKAD_ROOT:-$(git -C "$(dirname "$0")" rev-parse --show-toplevel)}/scripts/lib.sh"

N=ex-4-03
kubectl -n $N run test --image=nginx:1.27-alpine 2>&1 | head -2   # forbidden: must specify limits/requests
kubectl -n $N apply -f - <<'EOF'
apiVersion: v1
kind: LimitRange
metadata:
  name: defaults
spec:
  limits:
  - type: Container
    default:
      cpu: 200m
      memory: 256Mi
    defaultRequest:
      cpu: 100m
      memory: 128Mi
---
apiVersion: v1
kind: Pod
metadata:
  name: heavy
spec:
  containers:
  - name: heavy
    image: nginx:1.27-alpine
    resources:
      requests:
        cpu: 500m
        memory: 512Mi
      limits:
        cpu: "1"
        memory: 1Gi
EOF
kubectl -n $N create deployment light --image=nginx:1.27-alpine --replicas=2
kubectl -n $N rollout status deploy/light --timeout=90s
kubectl -n $N wait --for=condition=Ready pod/heavy --timeout=60s
sleep 2
kubectl -n $N describe quota compute-quota
kubectl -n $N get quota compute-quota -o jsonpath='{.status.used.requests\.cpu}' > "$CKAD_ANSWERS/4.03/quota-used.txt"
kubectl -n $N get pod heavy -o jsonpath='{.status.qosClass}' > "$CKAD_ANSWERS/4.03/qos.txt"
