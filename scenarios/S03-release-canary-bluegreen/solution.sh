#!/usr/bin/env bash
# solution - reference solution (ckad solution / ckad solve)
. "${CKAD_ROOT:-$(git -C "$(dirname "$0")" rev-parse --show-toplevel)}/scripts/lib.sh"

N=s03-release
kubectl -n $N apply -f - <<'EOF'
apiVersion: apps/v1
kind: Deployment
metadata:
  name: store-v2
spec:
  replicas: 1
  selector:
    matchLabels: { app: store, version: v2 }
  template:
    metadata:
      labels: { app: store, version: v2 }
    spec:
      containers:
      - name: store
        image: hashicorp/http-echo:1.0
        args: ["-text=store v2", "-listen=:5678"]
EOF
echo 25 > "$CKAD_ANSWERS/S03/canary-share.txt"     # 1 / (3 + 1)
kubectl -n $N rollout status deploy/store-v2 --timeout=90s

kubectl -n $N scale deploy store-v2 --replicas=3
kubectl -n $N rollout status deploy/store-v2 --timeout=90s
kubectl -n $N patch svc store -p '{"spec":{"selector":{"app":"store","version":"v2"}}}'
kubectl -n $N scale deploy store-v1 --replicas=0

kubectl -n $N patch deploy store-v2 -p '{"spec":{"strategy":{"type":"RollingUpdate","rollingUpdate":{"maxSurge":1,"maxUnavailable":0}}}}'
kubectl -n $N patch deploy store-v2 --type=json -p '[{"op":"replace","path":"/spec/template/spec/containers/0/args/0","value":"-text=store v2.1"}]'
kubectl -n $N annotate deploy store-v2 kubernetes.io/change-cause="hotfix v2.1" --overwrite
kubectl -n $N rollout status deploy/store-v2 --timeout=90s
kubectl -n $N rollout history deploy/store-v2

kubectl -n $N rollout undo deploy/store-v2
kubectl -n $N rollout status deploy/store-v2 --timeout=90s
sleep 3
