#!/usr/bin/env bash
# setup - prepares the cluster state for the task
. "${CKAD_ROOT:-$(git -C "$(dirname "$0")" rev-parse --show-toplevel)}/scripts/lib.sh"

N=s03-release
ns_fresh $N
kubectl -n $N apply -f - >/dev/null <<'EOF'
apiVersion: apps/v1
kind: Deployment
metadata:
  name: store-v1
spec:
  replicas: 3
  selector:
    matchLabels: { app: store, version: v1 }
  template:
    metadata:
      labels: { app: store, version: v1 }
    spec:
      containers:
      - name: store
        image: hashicorp/http-echo:1.0
        args: ["-text=store v1", "-listen=:5678"]
---
apiVersion: v1
kind: Service
metadata:
  name: store
spec:
  selector: { app: store }
  ports:
  - port: 80
    targetPort: 5678
---
apiVersion: networking.k8s.io/v1
kind: Ingress
metadata:
  name: store
spec:
  ingressClassName: traefik
  rules:
  - host: store.ckad.local
    http:
      paths:
      - path: /
        pathType: Prefix
        backend:
          service:
            name: store
            port: { number: 80 }
EOF
wait_deploy $N store-v1
