#!/usr/bin/env bash
# setup - prepares the cluster state for the task
. "${CKAD_ROOT:-$(git -C "$(dirname "$0")" rev-parse --show-toplevel)}/scripts/lib.sh"

N=ex-2-03
ns_fresh $N
kubectl -n $N apply -f - >/dev/null <<'EOF'
apiVersion: apps/v1
kind: Deployment
metadata:
  name: api-stable
spec:
  replicas: 4
  selector:
    matchLabels: { app: api, track: stable }
  template:
    metadata:
      labels: { app: api, track: stable }
    spec:
      containers:
      - name: api
        image: hashicorp/http-echo:1.0
        args: ["-text=v1", "-listen=:5678"]
---
apiVersion: v1
kind: Service
metadata:
  name: api
spec:
  selector: { app: api }
  ports:
  - port: 80
    targetPort: 5678
EOF
wait_deploy $N api-stable
