#!/usr/bin/env bash
# solution - reference solution (ckad solution / ckad solve)
. "${CKAD_ROOT:-$(git -C "$(dirname "$0")" rev-parse --show-toplevel)}/scripts/lib.sh"

N=ex-4-04
kubectl -n $N create serviceaccount pod-reader
kubectl -n $N apply -f - <<'EOF'
apiVersion: rbac.authorization.k8s.io/v1
kind: Role
metadata:
  name: read-pods
rules:
- apiGroups: [""]
  resources: ["pods"]
  verbs: ["get", "list", "watch"]
- apiGroups: [""]
  resources: ["pods/log"]
  verbs: ["get"]
---
apiVersion: v1
kind: ServiceAccount
metadata:
  name: no-api
automountServiceAccountToken: false
EOF
kubectl -n $N create rolebinding pod-reader-binding --role=read-pods --serviceaccount=$N:pod-reader
kubectl -n $N create deployment monitor --image=busybox:1.36 -- sleep infinity
kubectl -n $N set serviceaccount deployment/monitor pod-reader
kubectl -n $N create deployment batch --image=busybox:1.36 -- sleep infinity
kubectl -n $N set serviceaccount deployment/batch no-api
kubectl create token pod-reader -n $N --duration=1h > "$CKAD_ANSWERS/4.04/token.txt"
kubectl auth can-i --list -n $N --as=system:serviceaccount:$N:pod-reader | head
kubectl -n $N rollout status deploy/monitor --timeout=60s
kubectl -n $N rollout status deploy/batch --timeout=60s
