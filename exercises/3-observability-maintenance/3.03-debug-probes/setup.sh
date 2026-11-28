#!/usr/bin/env bash
# setup - prepares the cluster state for the task
. "${CKAD_ROOT:-$(git -C "$(dirname "$0")" rev-parse --show-toplevel)}/scripts/lib.sh"

N=ex-3-03
ns_fresh $N
kubectl -n $N apply -f - >/dev/null <<'EOF'
apiVersion: apps/v1
kind: Deployment
metadata:
  name: shop
spec:
  replicas: 3
  selector:
    matchLabels: { app: shop }
  template:
    metadata:
      labels: { app: shop }
    spec:
      containers:
      - name: shop
        image: ghcr.io/stefanprodan/podinfo:6.7.1
        ports:
        - containerPort: 9898
        livenessProbe:
          httpGet: { path: /healthz, port: 9999 }
          initialDelaySeconds: 2
          periodSeconds: 3
          failureThreshold: 2
        readinessProbe:
          httpGet: { path: /ready, port: 9898 }
          periodSeconds: 3
---
apiVersion: v1
kind: Service
metadata:
  name: shop
spec:
  selector: { app: shop }
  ports:
  - port: 80
    targetPort: 9898
EOF
