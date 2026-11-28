#!/usr/bin/env bash
# solution - reference solution (ckad solution / ckad solve)
. "${CKAD_ROOT:-$(git -C "$(dirname "$0")" rev-parse --show-toplevel)}/scripts/lib.sh"

N=ex-2-03
kubectl -n $N apply -f - <<'EOF'
apiVersion: apps/v1
kind: Deployment
metadata:
  name: api-canary
spec:
  replicas: 1                     # 1 / (4 + 1) = 20% of traffic
  selector:
    matchLabels: { app: api, track: canary }
  template:
    metadata:
      labels: { app: api, track: canary }
    spec:
      containers:
      - name: api
        image: hashicorp/http-echo:1.0
        args: ["-text=v2", "-listen=:5678"]
---
apiVersion: v1
kind: Service
metadata:
  name: api-canary
spec:
  selector: { app: api, track: canary }
  ports:
  - port: 80
    targetPort: 5678
EOF
kubectl -n $N rollout status deploy/api-canary --timeout=90s
# check the split: for i in $(seq 20); do wget -qO- api.ex-2-03; done | sort | uniq -c
