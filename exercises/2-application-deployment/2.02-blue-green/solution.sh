#!/usr/bin/env bash
# solution - reference solution (ckad solution / ckad solve)
. "${CKAD_ROOT:-$(git -C "$(dirname "$0")" rev-parse --show-toplevel)}/scripts/lib.sh"

N=ex-2-02
kubectl -n $N apply -f - <<'EOF'
apiVersion: apps/v1
kind: Deployment
metadata:
  name: web-green
  labels: { app: web, version: green }
spec:
  replicas: 2
  selector:
    matchLabels: { app: web, version: green }
  template:
    metadata:
      labels: { app: web, version: green }
    spec:
      containers:
      - name: web
        image: hashicorp/http-echo:1.0
        args: ["-text=green", "-listen=:8080"]
        ports:
        - containerPort: 8080
EOF
kubectl -n $N rollout status deploy/web-green --timeout=90s
kubectl -n $N patch svc web -p '{"spec":{"selector":{"app":"web","version":"green"}}}'
kubectl -n $N scale deploy web-blue --replicas=0
# rollback if something goes wrong: patch the selector back to blue + scale web-blue --replicas=2
